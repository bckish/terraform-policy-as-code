#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -f "$tmp/events.jsonl" "$tmp/private_network.json" "$tmp/unsafe_subnet_fixture.json"; rmdir "$tmp"' EXIT
terraform -chdir="$root/terraform" test -json -verbose > "$tmp/events.jsonl"
python3 "$root/scripts/extract_plans.py" "$tmp/events.jsonl" "$tmp"
count(){ docker run --rm -v "$root/policy:/policy:ro" -v "$tmp:/plans:ro" openpolicyagent/opa:1.22.4 eval --format raw --data /policy/terraform.rego --input "/plans/$1.json" 'count(data.main.deny)'; }
test "$(count private_network)" = 0
test "$(count unsafe_subnet_fixture)" = 2
echo 'PASS: OPA accepted the generated private mock plan and rejected the generated unsafe mock plan for two reasons'
