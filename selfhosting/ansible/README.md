## Ansible

### Install requirements

```bash
ansible-galaxy collection install -r requirements.yml
```

### Run for specific host

```bash
ansible-playbook playbooks/<playbook>.yml -l <host-name>
```

### SSH host checking

```bash
ssh-keyscan -p 22 123.45.67.89 >> /workspaces/selfhosting/ansible/cfg/known_hosts
```

### Changes check

```bash
ansible-playbook playbooks/test.yml --check --diff
```

### Reboot host

```bash
ansible <hostname> -i inventory/netbird.yml -b -m ansible.builtin.reboot
```

## Playbooks

### 00_Basic

First run:

```bash
ansible-playbook \
    -e first_run=true \
    -i inventory/oci.py \
    -i inventory/hotel.yml \
    playbooks/00_Basic.yml
```

Futher runs:

```bash
ansible-playbook \
    -i inventory/oci.py \
    -i inventory/hotel.yml \
    playbooks/00_Basic.yml
```

### 01_Generate_NetBird_Inventory

Collect netbird IPs

```bash
ansible-playbook \
  -i inventory/oci.py \
  -i inventory/hotel.yml \
  playbooks/01_Generate_NetBird_Inventory.yml
```

Create new inventory with updated IPs

```bash
./inventory/generate_netbird_inventory.py \
  --source inventory/oci.py \
  --source inventory/hotel.yml \
  --mapping inventory/netbird-ips.json \
  --output inventory/netbird.yml
```

### 02_Install_Docker

Run

```bash
ansible-playbook \
  -i inventory/netbird.yml \
  playbooks/02_Install_Docker.yml
```

### 03_Setup_k3s

```bash
ansible-playbook \
  -i inventory/netbird.yml \
  playbooks/03_Setup_k3s.yml
```

### 04_Install_argocd.yml

```bash
ansible-playbook \
  -i inventory/netbird.yml \
  playbooks/04_Install_argocd.yml
```

#### Admin creds

User: admin

Password:

```bash
sudo kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
```
