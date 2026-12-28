[Main](../README.md)

## [03] Ansible

### [03-01] Common

#### [03-01-01] Updated .ssh/known_hosts

```bash
./scripts/update_known_hosts_terraform.py
```

```bash
./scripts/update_known_hosts_tailscale.py
```

### [03-02] Playbooks

#### [03-02-01] Hardening SSH

```bash
ansible-playbook ansible/playbooks/common/configure_ssh.yml \
    -i ansible/inventory/terraform.py
```

#### [03-02-02] System update

```bash
ansible-playbook ansible/playbooks/common/upgrade_packages.yml \
    -i ansible/inventory/terraform.py
```

```bash
ansible-playbook ansible/playbooks/common/upgrade_packages.yml \
    -i ansible/inventory/tailscale.yml
```

#### [03-02-03] Users

```bash
ansible-playbook ansible/playbooks/common/configure_identities.yml \
    -i ansible/inventory/terraform.py
```

```bash
ansible-playbook ansible/playbooks/common/configure_identities.yml \
    -i ansible/inventory/tailscale.yml
```

#### [03-02-04] Tailscale

```bash
ansible-playbook ansible/playbooks/common/setup_tailscale.yml \
    -i ansible/inventory/terraform.py
```

```bash
ansible-playbook ansible/playbooks/common/create_tailscale_inventory.yml \
    -i ansible/inventory/terraform.py
```

#### [03-02-04] Setup k3s

```bash
ansible-playbook ansible/playbooks/k3s/setup.yml \
    -i ansible/inventory/tailscale.yml \
    -l localhost,oscar_delta
```

```bash
ansible-playbook ansible/playbooks/k3s/setup.yml \
    -i ansible/inventory/tailscale.yml \
    -l localhost,oscar_zulu
```

#### [03-02-05] Sync labels

```bash
ansible-playbook ansible/playbooks/k3s/sync_labels.yml \
    -i ansible/inventory/tailscale.yml \
    -l localhost,oscar_delta
```

<!-- ####################################################################### -->
<!-- ####################################################################### -->
<!-- ####################################################################### -->
<!-- ####################################################################### -->ß

#### [03-02-05] Reboot k3s cluster

```bash
ansible-playbook \
    -i ansible/inventory/netbird.yml \
    ansible/playbooks/k3s/reboot.yml
```

#### [03-02-05] Remove machine from k3s cluster

```bash
ansible-playbook \
    -i ansible/inventory/netbird.yml \
    -l %MACHINE_NAME% \
    ansible/playbooks/k3s/reset.yml
```

#### [03-02-06] ??? UPGRADE ???

#### [03-02-07] Setup Docker

```bash
ansible-playbook \
    -i ansible/inventory/netbird.yml \
    ansible/playbooks/common/setup_docker.yml
```

#### [03-02-08] Install ArgoCD

```bash
ansible-playbook \
    -i ansible/inventory/netbird.yml \
    ansible/playbooks/k3s/argocd.yml
```

[Main](../README.md)
