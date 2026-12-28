[Main](../README.md)

## [02] Hashicorp Terraform

### [02-01] Backend

```
terraform/infra/backend.tf
```

```
terraform {
  backend "oci" {
    # Required
    bucket    = "homelab-tf-state"
    namespace = "<bucket namespace>"
    # Optional
    key                 = "infra.tfstate"
    auth                = "APIKey"
    config_file_profile = "<OCI config profile>"
  }
}
```

See [01 OCI](./oci.md) documentation

### [02-02] Vault

#### [02-02-01] Get OCI ZULU Homelab Compartment ID

```bash
oci iam compartment list \
    --profile ZULU \
    --auth security_token \
    --query 'data[].{"name":"name", "id":"id"}' \
    --output table
```

#### [02-02-02] Get all OCI ZULU Vault secrets

```bash
oci vault secret list \
    --profile ZULU \
    --auth security_token \
    --compartment-id "$HOMELAB_COMPARTMENT_ID" \
    --all \
    --query 'data[].{"secret-name":"secret-name", "id":"id", "lifecycle-state":"lifecycle-state"}' \
    --output table
```

#### [02-02-03] Export Hashicorp Vault token

```bash
export VAULT_TOKEN="$(
  oci secrets secret-bundle get \
    --profile ZULU \
    --auth security_token \
    --secret-id "$VAULT_ROOT_TOKEN_SECRET_ID" \
    --query 'data."secret-bundle-content".content' \
    --raw-output \
    | base64 -d
)"
```

[Main](../README.md)
