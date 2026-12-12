#!/usr/bin/env bash

set -euo pipefail

OCI_DIR="${HOME}/.oci"
OCI_CONFIG="${OCI_DIR}/config"

mkdir -p "${OCI_DIR}"
chmod 700 "${OCI_DIR}"

source /workspaces/homelab/secrets/oci.env

# Create configuration only once.
if [[ ! -s "${OCI_CONFIG}" ]]; then
    cat >"${OCI_CONFIG}" <<EOF
[DELTA]
user=${DELTA_USER}
fingerprint=${DELTA_FINGERPRINT}
tenancy=${DELTA_TENANCY}
region=${DELTA_REGION}
key_file=${OCI_DIR}/delta_api_key.pem

[ZULU]
user=${ZULU_USER}
fingerprint=${ZULU_FINGERPRINT}
tenancy=${ZULU_TENANCY}
region=${ZULU_REGION}
key_file=${OCI_DIR}/zulu_api_key.pem
EOF

    chmod 600 "${OCI_CONFIG}"
    echo "Created OCI CLI configuration."
else
    echo "OCI CLI configuration already exists."
fi

# Copy API keys.
cp /workspaces/homelab/secrets/*_api_key.pem "${OCI_DIR}/"
chmod 600 "${OCI_DIR}"/*_api_key.pem
