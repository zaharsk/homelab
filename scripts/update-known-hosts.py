#!/usr/bin/env python3

import json
import os
import socket
import subprocess
import sys
import tempfile
from pathlib import Path


ROOT_DIR = Path(__file__).resolve().parents[1]
ANSIBLE_DIR = ROOT_DIR / "ansible"

INVENTORY_SOURCES = [
    ANSIBLE_DIR / "inventory" / "public.py",
    ANSIBLE_DIR / "inventory" / "hotel.yml",
    ANSIBLE_DIR / "inventory" / "netbird.yml",
]

KNOWN_HOSTS = Path.home() / ".ssh" / "known_hosts"

SSH_PORTS = [22, 2528]
CONNECT_TIMEOUT = 3
SCAN_TIMEOUT = 5


def get_inventory():
    command = ["ansible-inventory", "--list"]

    for source in INVENTORY_SOURCES:
        command.extend(["-i", str(source)])

    result = subprocess.run(
        command,
        cwd=ANSIBLE_DIR,
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)


def get_addresses(inventory):
    hostvars = inventory.get("_meta", {}).get("hostvars", {})

    return sorted({
        variables.get("ansible_host", hostname)
        for hostname, variables in hostvars.items()
        if variables.get("ansible_host", hostname)
    })


def find_ssh_port(address):
    for port in SSH_PORTS:
        try:
            with socket.create_connection(
                (address, port),
                timeout=CONNECT_TIMEOUT,
            ):
                print(f"SSH port found: {address}:{port}")
                return port

        except (OSError, TimeoutError):
            print(f"Unavailable: {address}:{port}")

    raise RuntimeError(
        f"No available SSH ports for {address}. "
        f"Checked: {SSH_PORTS}"
    )


def scan_host(address, port):
    result = subprocess.run(
        [
            "ssh-keyscan",
            "-H",
            "-T", str(SCAN_TIMEOUT),
            "-p", str(port),
            "-t", "ed25519,ecdsa,rsa",
            address,
        ],
        capture_output=True,
        text=True,
    )

    keys = [
        line
        for line in result.stdout.splitlines()
        if line.strip() and not line.startswith("#")
    ]

    if result.returncode != 0 or not keys:
        raise RuntimeError(
            f"Failed to retrieve SSH host keys: {address}:{port}"
        )

    return keys


def update_known_hosts(addresses):
    KNOWN_HOSTS.parent.mkdir(parents=True, exist_ok=True)

    fd, temp_path = tempfile.mkstemp(
        dir=KNOWN_HOSTS.parent,
        prefix=".known_hosts.",
    )

    try:
        with os.fdopen(fd, "w") as file:
            for address in addresses:
                print(f"\nChecking {address}...")

                port = find_ssh_port(address)
                keys = scan_host(address, port)

                for key in keys:
                    file.write(key + "\n")

            file.flush()
            os.fsync(file.fileno())

        os.chmod(temp_path, 0o600)
        os.replace(temp_path, KNOWN_HOSTS)

    except Exception:
        if os.path.exists(temp_path):
            os.unlink(temp_path)
        raise


def main():
    try:
        inventory = get_inventory()
        addresses = get_addresses(inventory)

        if not addresses:
            raise RuntimeError("Inventory contains no hosts")

        print(f"Found {len(addresses)} unique addresses")

        update_known_hosts(addresses)

        print(f"\nUpdated {KNOWN_HOSTS}")

    except Exception as error:
        print(f"\nERROR: {error}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
