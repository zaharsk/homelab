[Main](../README.md)

## [01] Oracle Cloud Infrasructure

### [01-01] Create session

```bash
oci session authenticate \
    --profile-name DELTA \
    --region eu-frankfurt-1
```

```bash
oci session authenticate \
    --profile-name ZULU \
    --region eu-amsterdam-1
```

### [01-02] Refresh session

```bash
oci session refresh \
    --profile DELTA
```

```bash
oci session refresh \
    --profile ZULU
```

```bash
oci session refresh --profile DELTA && oci session refresh --profile ZULU
```

### [01-03] Get root compartment ID

```bash
oci profile current \
	--profile DELTA \
	--query 'data.tenancy' \
	--raw-output
```

```bash
oci profile current \
	--profile ZULU \
	--query 'data.tenancy' \
	--raw-output
```

### [01-04] Create a bucket for Terraform state

```bash
oci os bucket create \
    --profile "$PROFILE" \
    --auth security_token \
    --compartment-id "$COMPARTMENT_OCID" \
    --region "$REGION_NAME" \
    --name homelab-tf-state \
    --public-access-type NoPublicAccess \
    --versioning Enabled
```

### [01-05] Get bucket information

```bash
oci os bucket get \
	--profile DELTA \
	--auth security_token \
	--bucket-name homelab-tf-state \
	--query 'data.{"name": "name", "namespace":"namespace"}, "id":"id"' \
	| jq
```

```bash
oci os bucket get \
	--profile ZULU \
	--auth security_token \
	--bucket-name homelab-tf-state \
	--query 'data.{"name": "name", "namespace":"namespace"}, "id":"id"' \
	| jq
```

### [01-06] Get bucket content

```bash
oci os object list \
    --profile ZULU \
    --auth security_token \
    --bucket-name homelab-tf-state \
    --query 'data[].{"name":"name", "time-created":"time-created", "time-modified":"time-modified"}' \
    --output table
```

### [01-07] Get Homelab compartment ID

```bash
oci iam compartment list \
    --profile DELTA \
    --auth security_token \
    --query 'data[].{"name":"name", "id":"id", "lifecycle-state":"lifecycle-state"}' \
    --output table
```

```bash
oci iam compartment list \
    --profile ZULU \
    --auth security_token \
    --query 'data[].{"name":"name", "id":"id", "lifecycle-state":"lifecycle-state"}' \
    --output table
```

### [01-08] Get all OCI Vaults

```bash
oci kms management vault list \
    --profile ZULU \
    --auth security_token \
	--compartment-id "$HOMELAB_COMPARTMENT_ID" \
	--all \
	--query 'data[].{"display-name":"display-name", "id":"id", "lifecycle-state":"lifecycle-state"}' \
    --output table
```

### [01-09] Get OCI Vault info

```bash
oci kms management vault get \
	--profile ZULU \
	--auth security_token \
	--vault-id "$HOMELAB_COMPARTMENT_ID" \
	--query 'data.{"crypto-endpoint":"crypto-endpoint", "display-name":"display-name", "lifecycle-state":"lifecycle-state", "management-endpoint":"management-endpoint"}' \
    | jq
```

### [01-10] Get Vault Master Encryption Key

```bash
oci kms management key list \
    --profile ZULU \
    --auth security_token \
    --compartment-id "$HOMELAB_COMPARTMENT_ID" \
    --endpoint "$VAULT_MANAGEMENT_ENDPOINT" \
    --all \
    --query 'data[].{"display-name":"display-name", "id":"id", "lifecycle-state":"lifecycle-state", "protection-mode":"protection-mode"}' \
    --output table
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
oci vault secret list \
    --profile ZULU \
    --auth security_token \
    --compartment-id "$HOMELAB_COMPARTMENT_ID" \
    --all \
    --query 'data[].{"secret-name":"secret-name", "id":"id", "lifecycle-state":"lifecycle-state"}' \
    --output table
```

### [01-11] Get one secret

#### [01-11-01] Get secret info

```bash
oci vault secret get \
	--profile ZULU \
    --auth security_token \
	--secret-id "$SECRET_ID" \
    --query 'data.{"current-version-number":"current-version-number", "id":"id", "lifecycle-state":"lifecycle-state", "secret-name":"secret-name"}' \
	| jq
```

#### [01-11-02] Get secret content

```bash
oci secrets secret-bundle get \
    --profile ZULU \
    --auth security_token \
    --secret-id "$SECRET_ID" \
    --query 'data."secret-bundle-content".content' \
    --raw-output \
    | base64 --decode && echo
```

### [01-12] Update secret from CLI

```bash
SECRET_CONTENT="UPDATED_SECRET_CONTENT"
oci vault secret update-base64 \
  --profile ZULU \
  --auth security_token \
  --secret-id "$SECRET_ID" \
  --secret-content-content "$(printf '%s' "$SECRET_CONTENT" | base64 -w 0)" \
  --secret-content-stage CURRENT \
  | jq '.data | {
    "secret-name": ."secret-name",
    "current-version-number": ."current-version-number"
    }'
```

### [01-13] Update secret from file

```bash
oci vault secret update-base64 \
  --profile ZULU \
  --auth security_token \
  --secret-id "$SECRET_ID" \
  --secret-content-content "$(base64 -w 0 path/to/file)" \
  --secret-content-stage CURRENT \
  | jq '.data | {
    "secret-name": ."secret-name",
    "current-version-number": ."current-version-number"
    }'
```

### [01-14] Delete secret

USE Terraform `terraform/infra/locals.tf`!

[Main](../README.md)
