[Main](../README.md)

## [01] Oracle Cloud Infrasructure

### [01-01] Create session

```bash
oci session authenticate --region eu-frankfurt-1 --profile-name DELTA
```

```bash
oci session authenticate --region eu-amsterdam-1 --profile-name ZULU
```

### [01-02] Refresh session

```bash
oci session refresh --profile DELTA
```

```bash
oci session refresh --profile ZULU
```

### [01-03] Get root compartment ID

```bash
oci iam compartment list --profile DELTA --auth security_token | jq -r '.data[0]."compartment-id"'
```

```bash
oci iam compartment list --profile ZULU --auth security_token | jq -r '.data[0]."compartment-id"'
```

### [01-04] Create a bucket for Terraform state

```bash
oci os bucket create \
    --profile %PROFILE_NAME% \
    --auth security_token \
    --compartment-id %PROFILE_TENANCY_OCID% \
    --region %PROFILE_REGION% \
    --name homelab-tf-state \
    --public-access-type NoPublicAccess \
    --versioning Enabled
```

### [01-05] Get bucket information

```bash
oci os bucket get \
	--profile %PROFILE_NAME% \
	--auth security_token \
    --bucket-name homelab-tf-state \
    | jq
```

```bash
oci os bucket get --auth security_token \
	--profile %PROFILE_NAME% \
    --bucket-name homelab-tf-state \
    --query 'data.{OCID: id, name: name}' \
    | jq
```

### [01-06] Get bucket content

```bash
oci os object list --auth security_token \
    --profile ZULU \
    --bucket-name homelab-tf-state \
    | jq
```

### [01-07] Get Homelab compartment ID

```bash
oci iam compartment list --auth security_token \
    --profile DELTA \
    | jq -r '.data[] | [."name", ."id"] | @tsv'
```

```bash
oci iam compartment list --auth security_token \
    --profile ZULU \
    | jq -r '.data[] | [."name", ."id"] | @tsv'
```

### [01-08] Get all OCI Vaults

```bash
oci kms management vault list --auth security_token --all \
    --profile ZULU \
	--compartment-id %HOMELAB_COMPARTMENT_ID% \
    | jq
```

### [01-09] Get OCI Vault info

```bash
oci kms management vault get --auth security_token \
    --profile ZULU \
    --vault-id %VAULT_ID% \
    | jq
```

### [01-10] Get Vault Master Encryption Key

```bash
oci kms management key list --auth security_token --all \
    --profile ZULU \
    --compartment-id %HOMELAB_COMPARTMENT_ID% \
    --endpoint %VAULT_MANAGEMENT_ENDPOINT% \
    | jq
```

### [01-11] Create OCI Vault secret from file

USE Terraform `terraform/infra/locals.tf`!

<!-- ```bash
SECRET_FILE_PATH="./secrets/ubuntu_authorized_key"
oci vault secret create-base64 --auth security_token \
	--profile ZULU \
	--compartment-id %HOMELAB_COMPARTMENT_ID% \
	--key-id %VAULT_Master_Encryption_Key% \
	--vault-id "%VAULT_ID%" \
	--secret-name "ubuntu-user-ssh-key" \
	--description "Homelab SSH private key for ubuntu user" \
	--secret-content-content "$(base64 -w 0 "$SECRET_FILE_PATH")" \
	| jq
``` -->

### [01-10] Get all OCI Vault secrets

```bash
oci vault secret list --auth security_token --all \
    --profile ZULU \
    --compartment-id %HOMELAB_COMPARTMENT_ID% \
    | jq -r '.data[] | [."secret-name", ."id"] | @tsv'
```

```bash
oci vault secret list --auth security_token --all \
    --profile ZULU \
    --compartment-id %HOMELAB_COMPARTMENT_ID% \
    | jq '.data[] | {
        "secret-name": ."secret-name",
        "vault-id": ."vault-id",
        id: .id
        }'
```

### [01-11] Get one secret

#### [01-11-01] Get secret info

```bash
oci vault secret get --auth security_token \
	--profile ZULU \
	--secret-id %SECRET_ID% \
	| jq
```

#### [01-11-02] Get secret content

```bash
oci secrets secret-bundle get --auth security_token \
        --profile ZULU \
        --secret-id %SECRET_ID% \
        | jq -r '."data" ."secret-bundle-content" ."content"' \
        | base64 --decode && echo
```

### [01-12] Update secret from CLI

```bash
SECRET_CONTENT="UPDATED_SECRET_CONTENT"
oci vault secret update-base64 --auth security_token \
  --profile ZULU \
  --secret-id %SECRET_ID% \
  --secret-content-content "$(printf '%s' "$SECRET_CONTENT" | base64 -w 0)" \
  --secret-content-stage CURRENT \
  | jq '."data" | {"current-version-number" : ."current-version-number"}'
```

### [01-13] Update secret from file

```bash
oci vault secret update-base64 \
  --auth security_token \
  --profile ZULU \
  --secret-id %SECRET_ID% \
  --secret-content-content "$(base64 -w 0 path/to/file)"
```

### [01-14] Delete secret

USE Terraform `terraform/infra/locals.tf`!

[Main](../README.md)
