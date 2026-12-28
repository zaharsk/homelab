#!/usr/bin/env python3

import json
import subprocess
import sys
from pathlib import Path


TERRAFORM_DIR = (
    Path(__file__).resolve().parents[2] / "terraform" / "infra"
)


def get_terraform_instances():
    result = subprocess.run(
        ["terraform", "output", "-json", "instances"],
        cwd=TERRAFORM_DIR,
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)


def generate_inventory():
    instances = get_terraform_instances()

    inventory = {
        "_meta": {
            "hostvars": {
                "localhost": {
                    "ansible_connection": "local",
                    "ansible_python_interpreter": sys.executable
                }
            }
        },
        "all": {
            "hosts": ["localhost"],
            "children": []
        }
    }

    for region in instances.values():
        for instance in region.values():
            hostname = instance["display_name"]

            address = (
                instance.get("public_ip")
                or instance.get("private_ip")
            )

            if not address:
                raise ValueError(
                    f"No IP address found for {hostname}"
                )

            inventory["_meta"]["hostvars"][hostname] = {
                "ansible_host": address
            }

            for group in instance.get("groups", []):
                if group not in inventory:
                    inventory[group] = {
                        "hosts": []
                    }

                inventory[group]["hosts"].append(hostname)

                if group not in inventory["all"]["children"]:
                    inventory["all"]["children"].append(group)

    return inventory


def main():
    if len(sys.argv) < 2 or sys.argv[1] == "--list":
        print(json.dumps(generate_inventory(), indent=2))
        return

    if sys.argv[1] == "--host":
        print("{}")
        return

    sys.exit(1)


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(f"Inventory error: {error}", file=sys.stderr)
        sys.exit(1)
