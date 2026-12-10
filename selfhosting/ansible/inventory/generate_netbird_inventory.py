#!/usr/local/py-utils/venvs/ansible-core/bin/python

import argparse
import json
import subprocess
from pathlib import Path

import yaml


parser = argparse.ArgumentParser()

parser.add_argument(
    "--source",
    required=True,
    action="append",
)

parser.add_argument("--mapping", required=True)
parser.add_argument("--output", required=True)

args = parser.parse_args()


# Resolve the original inventory.
command = ["ansible-inventory"]

for source in args.source:
    command.extend(["-i", source])

command.append("--list")

result = subprocess.run(
    command,
    check=True,
    capture_output=True,
    text=True,
)

inventory = json.loads(result.stdout)


# Load NetBird IP mapping.
with open(args.mapping, encoding="utf-8") as file:
    netbird_ips = json.load(file)


hostvars = inventory.get("_meta", {}).get("hostvars", {})

# Replace public addresses with NetBird addresses.
for hostname, netbird_ip in netbird_ips.items():
    if hostname not in hostvars:
        raise ValueError(f"Host {hostname} not found in source inventory")

    if not netbird_ip:
        raise ValueError(f"NetBird IP is empty for {hostname}")

    hostvars[hostname]["ansible_host"] = netbird_ip


# Convert Ansible's --list representation into static inventory format.
output_inventory = {
    "all": {
        "vars": inventory.get("all", {}).get("vars", {}),
        "children": {},
    }
}

for group_name, group_data in inventory.items():
    if group_name.startswith("_") or group_name == "all":
        continue

    group = {}

    if "vars" in group_data:
        group["vars"] = group_data["vars"]

    if "hosts" in group_data:
        group["hosts"] = {
            hostname: hostvars.get(hostname, {})
            for hostname in group_data["hosts"]
        }

    if "children" in group_data:
        group["children"] = {
            child: {}
            for child in group_data["children"]
        }

    output_inventory["all"]["children"][group_name] = group


# Write static YAML inventory.
output = Path(args.output)
output.parent.mkdir(parents=True, exist_ok=True)

output.write_text(
    yaml.safe_dump(
        output_inventory,
        allow_unicode=True,
        sort_keys=False,
    ),
    encoding="utf-8",
)

print(f"Generated inventory: {output}")
