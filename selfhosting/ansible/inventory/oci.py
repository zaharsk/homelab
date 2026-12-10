#!/usr/bin/env python3

import argparse
import json
import subprocess
import sys
from pathlib import Path


# Project structure:
# selfhosting/
# ├── ansible/inventory/oci.py
# └── terraform/infra/

PROJECT_ROOT = Path(__file__).resolve().parents[2]
TERRAFORM_DIR = PROJECT_ROOT / "terraform" / "infra"


def get_terraform_output():
    result = subprocess.run(
        [
            "terraform",
            f"-chdir={TERRAFORM_DIR}",
            "output",
            "-json",
            "ansible_inventory",
        ],
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)


def build_inventory(hosts):
    inventory = {
        "_meta": {
            "hostvars": {},
        },
        "all": {
            "children": [],
        },
    }

    for hostname, variables in hosts.items():
        hostvars = {
            key: value
            for key, value in variables.items()
            if key != "ansible_groups"
        }

        inventory["_meta"]["hostvars"][hostname] = hostvars

        groups = variables.get("ansible_groups", [])

        for group in groups:
            if group not in inventory:
                inventory[group] = {
                    "hosts": [],
                }
                inventory["all"]["children"].append(group)

            inventory[group]["hosts"].append(hostname)

    return inventory


def main():
    parser = argparse.ArgumentParser(
        description="OCI Terraform Dynamic Inventory"
    )

    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--list", action="store_true")
    group.add_argument("--host")

    args = parser.parse_args()

    if args.list:
        hosts = get_terraform_output()
        inventory = build_inventory(hosts)

        print(json.dumps(inventory, indent=2))

    elif args.host:
        print("{}")


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        print(error.stderr, file=sys.stderr)
        sys.exit(error.returncode)
    except (json.JSONDecodeError, TypeError, ValueError) as error:
        print(f"Invalid Terraform inventory output: {error}", file=sys.stderr)
        sys.exit(1)
    except Exception as error:
        print(f"Inventory error: {error}", file=sys.stderr)
        sys.exit(1)
