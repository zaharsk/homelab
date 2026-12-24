#!/usr/bin/env python3

import ipaddress
import json
import sys
from pathlib import Path

import yaml


def replace_host_addresses(groups, tailscale_ips):
    for group in groups.values():
        hosts = group.get("hosts", {})

        for hostname, host_vars in hosts.items():
            if hostname not in tailscale_ips:
                raise ValueError(
                    f"Missing Tailscale IP for host: {hostname}"
                )

            host_vars["ansible_host"] = tailscale_ips[hostname]

        children = group.get("children", {})
        if children:
            replace_host_addresses(children, tailscale_ips)


def main():
    source = Path(sys.argv[1])
    destination = Path(sys.argv[2])

    tailscale_ips = json.load(sys.stdin)

    for hostname, address in tailscale_ips.items():
        ipaddress.IPv4Address(address)

    with source.open("r", encoding="utf-8") as file:
        inventory = yaml.safe_load(file)

    replace_host_addresses(
        inventory["all"]["children"],
        tailscale_ips,
    )

    destination.parent.mkdir(parents=True, exist_ok=True)

    with destination.open("w", encoding="utf-8") as file:
        yaml.safe_dump(
            inventory,
            file,
            allow_unicode=True,
            sort_keys=False,
            default_flow_style=False,
        )

    print(f"Tailscale inventory generated: {destination}")


if __name__ == "__main__":
    main()
