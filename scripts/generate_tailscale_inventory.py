#!/usr/bin/env python3

import ipaddress
import json
import subprocess
import sys
from pathlib import Path

import yaml


ROOT_DIR = Path(__file__).resolve().parents[1]

SOURCE_INVENTORY = (
    ROOT_DIR / "ansible" / "inventory" / "terraform.py"
)


def get_source_inventory():
    result = subprocess.run(
        [
            sys.executable,
            str(SOURCE_INVENTORY),
            "--list",
        ],
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)


def convert_group(inventory, group_name):
    source_group = inventory[group_name]

    group = {}

    # Preserve group variables.
    if "vars" in source_group:
        group["vars"] = source_group["vars"].copy()

    # Convert host list into a static inventory mapping.
    if "hosts" in source_group:
        group["hosts"] = {
            hostname: {}
            for hostname in source_group["hosts"]
        }

    # Recursively preserve nested groups.
    if "children" in source_group:
        group["children"] = {
            child_name: convert_group(inventory, child_name)
            for child_name in source_group["children"]
        }

    return group


def generate_inventory(inventory, tailscale_ips):
    hostvars = inventory["_meta"]["hostvars"]

    # Validate addresses and hostnames.
    for hostname, address in tailscale_ips.items():
        ipaddress.IPv4Address(address)

        if hostname not in hostvars:
            raise ValueError(
                f"Unknown host in Tailscale inventory: {hostname}"
            )

    # Preserve all host variables.
    hosts = {
        hostname: variables.copy()
        for hostname, variables in hostvars.items()
    }

    # Replace only ansible_host.
    for hostname, address in tailscale_ips.items():
        hosts[hostname]["ansible_host"] = address

    # Preserve all groups and their hierarchy.
    children = {
        group_name: convert_group(inventory, group_name)
        for group_name in inventory["all"].get("children", [])
    }

    result = {
        "all": {
            "hosts": hosts,
            "children": children,
        }
    }

    # Preserve variables defined on the all group.
    if "vars" in inventory["all"]:
        result["all"]["vars"] = inventory["all"]["vars"].copy()

    return result


def main():
    if len(sys.argv) != 2:
        raise ValueError(
            "Usage: generate_tailscale_inventory.py DESTINATION"
        )

    if sys.stdin.isatty():
        raise ValueError(
            "Expected Tailscale IP JSON through stdin. "
            "Run this script through the Ansible playbook."
        )

    destination = Path(sys.argv[1]).resolve()

    try:
        tailscale_ips = json.load(sys.stdin)
    except json.JSONDecodeError as error:
        raise ValueError(
            f"Invalid JSON received through stdin: {error}"
        ) from error

    if not isinstance(tailscale_ips, dict) or not tailscale_ips:
        raise ValueError(
            "Tailscale IP input must be a non-empty JSON object."
        )

    inventory = get_source_inventory()

    tailscale_inventory = generate_inventory(
        inventory,
        tailscale_ips,
    )

    destination.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    with destination.open("w", encoding="utf-8") as file:
        yaml.safe_dump(
            tailscale_inventory,
            file,
            allow_unicode=True,
            sort_keys=False,
            default_flow_style=False,
        )

    print(f"Tailscale inventory generated: {destination}")


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(
            f"[ERROR] {error}",
            file=sys.stderr,
        )
        sys.exit(1)
