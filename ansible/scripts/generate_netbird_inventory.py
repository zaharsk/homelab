#!/usr/bin/env python3

import argparse
import json
import sys

import yaml


def main():
    parser = argparse.ArgumentParser(
        description="Generate a complete inventory with NetBird IP addresses."
    )

    parser.add_argument(
        "--netbird-ips",
        required=True,
        help="JSON mapping of inventory hostnames to NetBird IP addresses.",
    )

    args = parser.parse_args()

    try:
        netbird_ips = json.loads(args.netbird_ips)
        source_inventory = json.load(sys.stdin)
    except json.JSONDecodeError as error:
        parser.error(f"Invalid JSON input: {error}")

    if not isinstance(netbird_ips, dict):
        parser.error("NetBird IP mapping must be a JSON object.")

    metadata = source_inventory.pop("_meta", {})
    hostvars = metadata.get("hostvars", {})

    for hostname, address in netbird_ips.items():
        if not isinstance(address, str) or not address.strip():
            parser.error(f"Invalid NetBird IP address for {hostname}.")

        if hostname not in hostvars:
            parser.error(
                f"Host {hostname} does not exist in source inventory.")

        hostvars[hostname]["ansible_host"] = address.strip()

    def convert_group(name):
        group = source_inventory.get(name)

        # Ansible may reference an empty group such as "ungrouped"
        # without including it as a separate entry in the JSON output.
        if group is None:
            return None

        result = {
            key: value
            for key, value in group.items()
            if key not in ("hosts", "children")
        }

        hosts = group.get("hosts", [])

        if hosts:
            result["hosts"] = {
                hostname: hostvars.get(hostname, {})
                for hostname in hosts
            }

        children = {}

        for child in group.get("children", []):
            converted = convert_group(child)

            if converted is not None:
                children[child] = converted

        if children:
            result["children"] = children

        return result

    if "all" not in source_inventory:
        parser.error("Source inventory does not contain the 'all' group.")

    inventory = {
        "all": convert_group("all")
    }

    yaml.safe_dump(
        inventory,
        sys.stdout,
        sort_keys=False,
        allow_unicode=True,
    )


if __name__ == "__main__":
    main()
