[Main](../README.md)

## [03] Ansible

### [03-01] Common

#### [03-01-01] Updated .ssh/known_hosts

```bash
./scripts/update-known-hosts.py
```

### [03-02] Playbooks

#### [03-02-01] Hardening SSH

```bash
ansible-playbook \
    -i ansible/inventory/public.py \
    -i ansible/inventory/hotel.yml \
    ansible/playbooks/common/hardening_ssh.yml
```

#### [03-02-02] System update

```bash
ansible-playbook \
    -i ansible/inventory/public.py \
    -i ansible/inventory/hotel.yml \
    ansible/playbooks/common/system_update.yml
```

#### [03-02-03] Users

```bash
ansible-playbook \
    -i ansible/inventory/public.py \
    -i ansible/inventory/hotel.yml \
    ansible/playbooks/common/users.yml
```

#### [03-02-04] Netbird

```bash
ansible-playbook \
    -i ansible/inventory/public.py \
    -i ansible/inventory/hotel.yml \
    ansible/playbooks/common/netbird.yml
```

#### [03-02-04] Setup k3s

```bash
ansible-playbook \
    -i ansible/inventory/netbird.yml \
    ansible/playbooks/k3s/setup.yml
```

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
