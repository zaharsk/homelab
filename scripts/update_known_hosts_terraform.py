#!/usr/bin/env python3

import json
import subprocess
import sys
from pathlib import Path


TERRAFORM_DIR = (
    Path(__file__).resolve().parents[1] / "terraform" / "infra"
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


def get_terraform_instances():
    output = run_command(
        ["terraform", "output", "-json", "instances"],
        cwd=TERRAFORM_DIR,
    )

    return json.loads(output)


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


def update_known_hosts(instances):
    KNOWN_HOSTS.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    KNOWN_HOSTS.touch(exist_ok=True)

    additions = []

    for region in instances.values():
        for instance in region.values():
            hostname = instance["display_name"]
            public_ip = instance.get("public_ip")

            if not public_ip:
                print(
                    f"[SKIPPED] {hostname}: no public IP",
                    flush=True,
                )
                continue

            entry = f"[{public_ip}]:{SSH_PORT}"

            print(f"\n[PROCESSING] {hostname}", flush=True)
            print(f"  Public IP: {public_ip}", flush=True)

            scanned_keys, scanned_lines = scan_host(public_ip)
            existing_keys = get_existing_keys(entry)

            if existing_keys:
                if not existing_keys.intersection(scanned_keys):
                    raise RuntimeError(
                        f"SSH host key mismatch for {entry}"
                    )

                print(
                    f"  [SKIPPED] Already in known_hosts",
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
    instances = get_terraform_instances()
    update_known_hosts(instances)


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
