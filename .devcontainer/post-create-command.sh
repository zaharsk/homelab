#!/usr/bin/env bash

set -ueo pipefail

echo "${GIT_PUBLIC_KEY}" >~/.ssh/id_ed25519.pub

git config --global user.name "${GIT_USER_NAME}"
git config --global user.email "${GIT_USER_EMAIL}"
git config --global user.signingkey ~/.ssh/id_ed25519.pub

git config --global gpg.format ssh
git config --global commit.gpgsign true

git config --global pull.rebase true
git config --global merge.ff only

git config --global init.defaultBranch main

git config core.hooksPath .githooks

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### OCI
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

bash -c "$(curl -L https://raw.githubusercontent.com/oracle/oci-cli/master/scripts/install/install.sh)" -- --accept-all-defaults

OCI_DIR="${HOME}/.oci"
OCI_CONFIG="${OCI_DIR}/config"

mkdir -p "$OCI_DIR"
chmod 700 "$OCI_DIR"

# Create private key placeholders if they don't exist.
for account in delta zulu; do
    key="${OCI_DIR}/${account}_api_key.pem"

    if [[ ! -f "$key" ]]; then
        echo "OCI API key missing: $key"
    fi
done

# Create configuration only once.
if [[ ! -f "$OCI_CONFIG" ]]; then
    cat >"$OCI_CONFIG" <<EOF
[DELTA]
region=eu-frankfurt-1
key_file=${OCI_DIR}/delta_api_key.pem

[ZULU]
region=eu-amsterdam-1
key_file=${OCI_DIR}/zulu_api_key.pem
EOF

    chmod 600 "$OCI_CONFIG"
    echo "Created OCI CLI configuration."
else
    echo "OCI CLI configuration already exists."
fi

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Ansible
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

/usr/local/py-utils/venvs/ansible-core/bin/python -m pip install netaddr kubernetes
