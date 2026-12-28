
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

    if "vars" in source_group:
        group["vars"] = source_group["vars"].copy()

    if "hosts" in source_group:
        group["hosts"] = {
            hostname: {}
            for hostname in source_group["hosts"]
        }

    if "children" in source_group:
        group["children"] = {
            child_name: convert_group(inventory, child_name)
            for child_name in source_group["children"]
        }

    return group


def get_group_hosts(inventory, group_name):
    if group_name not in inventory:
        raise ValueError(
            f"Cluster group not found in source inventory: {group_name}"
        )

    hosts = set()

    def collect(name):
        group = inventory[name]

        hosts.update(group.get("hosts", []))

        for child_name in group.get("children", []):
            collect(child_name)

    collect(group_name)

    return hosts


def filter_group(inventory, group_name, selected_hosts):
    source_group = inventory[group_name]

    group = {}

    if "vars" in source_group:
        group["vars"] = source_group["vars"].copy()

    hosts = {
        hostname: {}
        for hostname in source_group.get("hosts", [])
        if hostname in selected_hosts
    }

    if hosts:
        group["hosts"] = hosts

    children = {}

    for child_name in source_group.get("children", []):
        child = filter_group(
            inventory,
            child_name,
            selected_hosts,
        )

        if child:
            children[child_name] = child

    if children:
        group["children"] = children

    return group if group else None


def generate_inventory(inventory, tailscale_ips):
    hostvars = inventory["_meta"]["hostvars"]

    for hostname, address in tailscale_ips.items():
        ipaddress.IPv4Address(address)

        if hostname not in hostvars:
            raise ValueError(
                f"Unknown host in Tailscale inventory: {hostname}"
            )

    hosts = {
        hostname: variables.copy()
        for hostname, variables in hostvars.items()
    }

    for hostname, address in tailscale_ips.items():
        hosts[hostname]["ansible_host"] = address

    children = {
        group_name: convert_group(inventory, group_name)
        for group_name in inventory["all"].get("children", [])
    }

    return {
        "all": {
            "hosts": hosts,
            "children": children,
            **(
                {"vars": inventory["all"]["vars"].copy()}
                if "vars" in inventory["all"]
                else {}
            ),
        }
    }


def generate_cluster_inventory(
    inventory,
    full_inventory,
    cluster_name,
):
    group_name = cluster_name.replace("-", "_")

    cluster_hosts = get_group_hosts(
        inventory,
        group_name,
    )

    if not cluster_hosts:
        raise ValueError(
            f"Cluster group contains no hosts: {group_name}"
        )

    # Include localhost for local tasks and secret retrieval.
    selected_hosts = cluster_hosts | {"localhost"}

    source_children = inventory["all"].get("children", [])

    children = {}

    for child_name in source_children:
        group = filter_group(
            inventory,
            child_name,
            selected_hosts,
        )

        if group:
            children[child_name] = group

    full_hosts = full_inventory["all"]["hosts"]

    hosts = {
        hostname: variables.copy()
        for hostname, variables in full_hosts.items()
        if hostname in selected_hosts
    }

    return {
        "all": {
            "hosts": hosts,
            "children": children,
            **(
                {"vars": full_inventory["all"]["vars"].copy()}
                if "vars" in full_inventory["all"]
                else {}
            ),
        }
    }


def write_inventory(destination, inventory):
    destination.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    with destination.open("w", encoding="utf-8") as file:
        yaml.safe_dump(
            inventory,
            file,
            allow_unicode=True,
            sort_keys=False,
            default_flow_style=False,
        )

    print(f"Inventory generated: {destination}")


def main():
    if len(sys.argv) != 2:
        raise ValueError(
            "Usage: generate_tailscale_inventory.py DESTINATION"
        )

    if sys.stdin.isatty():
        raise ValueError(
            "Expected JSON input through stdin."
        )

    destination = Path(sys.argv[1]).resolve()

    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError as error:
        raise ValueError(
            f"Invalid JSON input: {error}"
        ) from error

    tailscale_ips = payload.get("tailscale_ips")
    cluster_names = payload.get("cluster_names")

    if not isinstance(tailscale_ips, dict) or not tailscale_ips:
        raise ValueError(
            "tailscale_ips must be a non-empty object."
        )

    if not isinstance(cluster_names, list) or not cluster_names:
        raise ValueError(
            "cluster_names must be a non-empty list."
        )

    if not all(
        isinstance(name, str) and name.strip()
        for name in cluster_names
    ):
        raise ValueError(
            "Every cluster name must be a non-empty string."
        )

    if len(cluster_names) != len(set(cluster_names)):
        raise ValueError(
            "Duplicate cluster names are not allowed."
        )

    inventory = get_source_inventory()

    full_inventory = generate_inventory(
        inventory,
        tailscale_ips,
    )

    write_inventory(
        destination,
        full_inventory,
    )

    for cluster_name in cluster_names:
        cluster_inventory = generate_cluster_inventory(
            inventory,
            full_inventory,
            cluster_name,
        )

        cluster_destination = destination.parent / (
            f"cluster_{cluster_name.replace('-', '_')}.yml"
        )

        write_inventory(
            cluster_destination,
            cluster_inventory,
        )


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(
            f"[ERROR] {error}",
            file=sys.stderr,
        )
        sys.exit(1)
