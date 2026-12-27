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
        [sys.executable, str(SOURCE_INVENTORY), "--list"],
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)


def generate_inventory(inventory, tailscale_ips):
    hostvars = inventory["_meta"]["hostvars"]

    hosts = {}

    for hostname, address in tailscale_ips.items():
        ipaddress.IPv4Address(address)

        if hostname not in hostvars:
            raise ValueError(
                f"Unknown host in Tailscale inventory: {hostname}"
            )

        hosts[hostname] = {
            "ansible_host": address,
        }

    return {
        "all": {
            "hosts": hosts,
        }
    }


def main():
    if len(sys.argv) != 2:
        raise ValueError(
            "Usage: generate_tailscale_inventory.py DESTINATION"
        )

    destination = Path(sys.argv[1]).resolve()

    tailscale_ips = json.load(sys.stdin)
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
    main()
