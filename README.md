# Terraform Policy as Code

An original policy-as-code example that validates a small AWS network design with Open Policy Agent (OPA) and Conftest. The policies prevent public subnets and require mandatory ownership tags.

## Validate locally

```bash
terraform -chdir=terraform init -backend=false -input=false
terraform -chdir=terraform fmt -check
terraform -chdir=terraform validate
terraform -chdir=terraform test
docker run --rm -v "$PWD/policy:/policy:ro" openpolicyagent/opa:1.22.4 test /policy -v
```

## Guardrails

- Every managed resource in this lab needs nonempty `owner` and `environment` tags; missing tag objects are rejected. Deletions and data resources are excluded.
- A subnet must not map public IPs on launch.

This is intentionally small and local-first. Extend it with remote state, organization policies, exception workflows, and CI pull-request checks before using it for production infrastructure.

Verified 26 November 2026: Terraform validation and one mocked network plan passed, and all four OPA tests passed against synthetic Terraform plan shapes, including missing/blank tags and public subnet rejection. No real Terraform plan or apply was executed. A real plan-policy integration and exceptions for non-taggable resource types require separate validation before production use.

## Generated mock-plan policy gate

```bash
terraform -chdir=terraform init -backend=false -input=false
bash scripts/verify-generated-plan.sh
```

Terraform 1.7+ tests use a mocked AWS provider to produce two actual `terraform test -json -verbose` plan events: a private network and an intentionally unsafe synthetic subnet fixture. The extractor passes only their resource changes to local OPA. An unspecified or unknown subnet public-IP setting is rejected rather than assumed safe. Verified 30 November 2026: all five OPA unit tests passed; OPA accepted the generated private mock plan with zero violations and rejected the generated negative fixture with exactly two violations (public addressing and missing/blank tags). No real AWS provider request or apply was executed. The negative fixture must never be deployed; production plans, policy exceptions, non-taggable resource types and broader security controls remain separate validation.
