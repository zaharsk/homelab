#!/usr/bin/env python3

import subprocess
import sys
from pathlib import Path

import yaml


ROOT_DIR = Path(__file__).resolve().parents[1]

TAILSCALE_INVENTORY = (
    ROOT_DIR / "ansible" / "inventory" / "tailscale.yml"
)

SSH_PORT = 2528
KNOWN_HOSTS = Path.home() / ".ssh" / "known_hosts"


def run_command(command, cwd=None):
    result = subprocess.run(
        command,
        cwd=cwd,
        capture_output=True,
        text=True,
    )

    if result.returncode != 0:
        raise RuntimeError(
            f"Command failed: {' '.join(command)}\n"
            f"Exit code: {result.returncode}\n"
            f"STDOUT:\n{result.stdout}\n"
            f"STDERR:\n{result.stderr}"
        )

    return result.stdout.strip()


def get_tailscale_hosts():
    if not TAILSCALE_INVENTORY.is_file():
        raise FileNotFoundError(
            f"Tailscale inventory not found: {TAILSCALE_INVENTORY}"
        )

    output = run_command([
        "ansible-inventory",
        "-i", str(TAILSCALE_INVENTORY),
        "--list",
    ])

    inventory = yaml.safe_load(output)

    try:
        return inventory["_meta"]["hostvars"]
    except (TypeError, KeyError):
        raise ValueError(
            f"Invalid Ansible inventory output: {TAILSCALE_INVENTORY}"
        ) from None


def get_existing_keys(entry):
    result = subprocess.run(
        [
            "ssh-keygen",
            "-F", entry,
            "-f", str(KNOWN_HOSTS),
        ],
        capture_output=True,
        text=True,
    )

    if result.returncode not in (0, 1):
        raise RuntimeError(
            f"Failed to inspect known_hosts entry: {entry}\n"
            f"{result.stderr}"
        )

    return {
        (fields[1], fields[2])
        for line in result.stdout.splitlines()
        if not line.startswith("#")
        and len(fields := line.split()) >= 3
    }


def scan_host(ip):
    result = subprocess.run(
        [
            "ssh-keyscan",
            "-T", "5",
            "-p", str(SSH_PORT),
            ip,
        ],
        capture_output=True,
        text=True,
    )

    lines = [
        line
        for line in result.stdout.splitlines()
        if line.strip() and not line.startswith("#")
    ]

    if not lines:
        raise RuntimeError(
            f"No SSH host keys received from {ip}\n"
            f"{result.stderr}"
        )

    keys = {
        (fields[1], fields[2])
        for line in lines
        if len(fields := line.split()) >= 3
    }

    return keys, lines


def update_known_hosts(hosts):
    KNOWN_HOSTS.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    KNOWN_HOSTS.touch(exist_ok=True)

    additions = []

    for hostname, host_vars in hosts.items():
        tailscale_ip = host_vars.get("ansible_host")

        if not tailscale_ip:
            print(
                f"[SKIPPED] {hostname}: no Tailscale IP",
                flush=True,
            )
            continue

        entry = f"[{tailscale_ip}]:{SSH_PORT}"

        print(f"\n[PROCESSING] {hostname}", flush=True)
        print(f"  Tailscale IP: {tailscale_ip}", flush=True)

        scanned_keys, scanned_lines = scan_host(tailscale_ip)
        existing_keys = get_existing_keys(entry)

        if existing_keys:
            if not existing_keys.intersection(scanned_keys):
                raise RuntimeError(
                    f"SSH host key mismatch for {entry}"
                )

            print(
                "  [SKIPPED] Already in known_hosts",
                flush=True,
            )
            continue

        additions.extend(
            line.replace(
                line.split()[0],
                entry,
                1,
            )
            for line in scanned_lines
        )

        print(
            f"  [ADDED] {entry}",
            flush=True,
        )

    if additions:
        with KNOWN_HOSTS.open(
            "a",
            encoding="utf-8",
        ) as file:
            file.write("\n".join(additions) + "\n")

        print(
            f"\n[COMPLETE] Added {len(additions)} SSH key entries.",
            flush=True,
        )
    else:
        print(
            "\n[COMPLETE] No changes required.",
            flush=True,
        )


def main():
    hosts = get_tailscale_hosts()
    update_known_hosts(hosts)


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(
            f"\n[ERROR] {error}",
            file=sys.stderr,
            flush=True,
        )
        sys.exit(1)
