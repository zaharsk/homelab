#!/usr/bin/env python3

import json
import subprocess
import sys
from pathlib import Path


# ============================================================
# Configuration
# ============================================================

INVENTORY_FILES = [
    "ansible/inventory/public.yml",
    "ansible/inventory/tailscale.yml",
]

SSH_PORTS = [22, 2528]

KNOWN_HOSTS = Path.home() / ".ssh" / "known_hosts"


# ============================================================
# Helpers
# ============================================================

def run_command(command):
    return subprocess.run(
        command,
        capture_output=True,
        text=True,
        check=False,
    )


def load_inventory(inventory_file):
    result = run_command([
        "ansible-inventory",
        "-i", inventory_file,
        "--list",
    ])

    if result.returncode != 0:
        print(f"[ERROR] Cannot load inventory: {inventory_file}")
        print(result.stderr.strip())
        return {}

    inventory = json.loads(result.stdout)

    return inventory.get("_meta", {}).get("hostvars", {})


def known_host_exists(host, port):
    target = host if port == 22 else f"[{host}]:{port}"

    result = run_command([
        "ssh-keygen",
        "-F", target,
        "-f", str(KNOWN_HOSTS),
    ])

    return result.returncode == 0


def scan_host(host, port):
    result = run_command([
        "ssh-keyscan",
        "-T", "5",
        "-p", str(port),
        host,
    ])

    if result.returncode != 0 or not result.stdout.strip():
        return False

    with KNOWN_HOSTS.open("a") as known_hosts:
        known_hosts.write(result.stdout)

    return True


# ============================================================
# Main
# ============================================================

def main():
    if not KNOWN_HOSTS.exists():
        KNOWN_HOSTS.parent.mkdir(parents=True, exist_ok=True)
        KNOWN_HOSTS.touch(mode=0o600)

    hosts = {}

    for inventory_file in INVENTORY_FILES:
        print(f"\n[INVENTORY] {inventory_file}")

        inventory_hosts = load_inventory(inventory_file)

        for hostname, variables in inventory_hosts.items():
            target = variables.get("ansible_host", hostname)
            hosts[target] = hostname

    print(f"\nFound {len(hosts)} unique hosts.")

    for address, hostname in hosts.items():
        print(f"\n[HOST] {hostname} ({address})")

        for port in SSH_PORTS:
            if known_host_exists(address, port):
                print(f"[SKIP] Port {port}: entry already exists.")
                continue

            print(f"[SCAN] Trying port {port}...")

            if scan_host(address, port):
                print(f"[OK] Host key added (port {port}).")
                break
        else:
            print("[WARN] No SSH connection on configured ports.")


if __name__ == "__main__":
    main()
