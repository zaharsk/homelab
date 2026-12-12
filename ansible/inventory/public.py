#!/usr/bin/env python3

import json
import subprocess
import sys
from pathlib import Path


ROOT_DIR = Path(__file__).resolve().parents[2]
TERRAFORM_DIR = ROOT_DIR / "terraform" / "infra"


def terraform_output(name):
    result = subprocess.run(
        ["terraform", "output", "-json", name],
        cwd=TERRAFORM_DIR,
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)


def get_inventory():
    inventory = {
        "_meta": {
            "hostvars": {}
        },
        "all": {
            "children": []
        }
    }

    groups = {}

    regions = ("delta", "zulu")

    for region in regions:
        instances = terraform_output(
            f"{region}_compute_instances"
        )

        inventory["all"]["children"].append(region)

        inventory[region] = {
            "hosts": []
        }

        for instance in instances.values():
            if instance["state"] != "RUNNING":
                continue

            hostname = instance["display_name"]

            inventory[region]["hosts"].append(hostname)

            inventory["_meta"]["hostvars"][hostname] = {
                "ansible_host": instance["public_ip"],
                "ansible_user": "ubuntu",
                "ansible_ssh_private_key_file": str(
                    ROOT_DIR / "secrets" / "ubuntu_authorized_key"
                ),
                "private_ip": instance["private_ip"],
                "oci_instance_id": instance["id"],
                "oci_shape": instance["shape"],
                "oci_region": region,
            }

            for group in instance["groups"]:
                groups.setdefault(group, []).append(hostname)

    for group, hosts in groups.items():
        inventory["all"]["children"].append(group)

        inventory[group] = {
            "hosts": hosts
        }

    return inventory


def main():
    if len(sys.argv) == 2 and sys.argv[1] == "--list":
        print(json.dumps(get_inventory(), indent=2))
    elif len(sys.argv) == 3 and sys.argv[1] == "--host":
        print(json.dumps({}))
    else:
        sys.exit(1)


if __name__ == "__main__":
    main()
