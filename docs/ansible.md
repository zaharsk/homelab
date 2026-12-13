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
    ansible/playbooks/common/netbird.yml \
    --ask-vault-pass
```

[Main](../README.md)
