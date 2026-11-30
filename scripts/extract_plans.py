"""Extract only the named mock-test plan resource changes, never real plan data."""
import json
import sys
from pathlib import Path


def main():
    source, target = map(Path, sys.argv[1:])
    wanted = {"private_network", "unsafe_subnet_fixture"}
    found = set()
    for line in source.read_text().splitlines():
        event = json.loads(line)
        run = event.get("@testrun")
        if event.get("type") != "test_plan" or run not in wanted:
            continue
        if run in found:
            raise ValueError(f"duplicate test plan: {run}")
        changes = event["test_plan"]["resource_changes"]
        if not changes:
            raise ValueError(f"missing resource changes: {run}")
        (target / f"{run}.json").write_text(json.dumps({"resource_changes": changes}))
        found.add(run)
    if found != wanted:
        raise ValueError(f"missing mock-test plans: {wanted - found}")


if __name__ == "__main__":
    main()
