[Main](../README.md)

## [01] Oracle Cloud Infrasructure

## [01-01] Create session

```bash
oci session authenticate --region eu-frankfurt-1 --profile-name DELTA
```

```bash
oci session authenticate --region eu-amsterdam-1 --profile-name ZULU
```

## [01-02] Refresh session

```bash
oci session refresh --profile DELTA
```

```bash
oci session refresh --profile ZULU
```

## [01-03] Get compartment ID

```bash
oci iam compartment list --profile DELTA --auth security_token | jq -r '.data[0]."compartment-id"'
```

```bash
oci iam compartment list --profile ZULU --auth security_token | jq -r '.data[0]."compartment-id"'
```

## [01-04] Create a bucket for Terraform state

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

## [01-05] Get bucket information

```bash
oci os bucket get \
	--profile %PROFILE_NAME% \
	--auth security_token \
    --bucket-name homelab-tf-state \
    | jq
```

```bash
oci os bucket get \
	--profile %PROFILE_NAME% \
	--auth security_token \
    --bucket-name homelab-tf-state \
    --query 'data.{OCID: id, name: name}' \
    | jq
```

## [01-06] Get bucket content

```bash
oci os object list \
    --profile ZULU \
    --auth security_token \
    --bucket-name homelab-tf-state \
    | jq
```

[Main](../README.md)
