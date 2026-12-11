[Back](../README.md)

## 01 Oracle Cloud Infrasructure

## 01-01 Copy keys

```bash
./scripts/oci_config_init.sh
```

## 01-02 Create a bucket for Terraform state

```bash
oci os bucket create \
    --name homelab-tf-state \
    --compartment-id <profile tenancy OCID> \
    --profile <profile name> \
    --region <profile region> \
    --public-access-type NoPublicAccess \
    --versioning Enabled
```

## 01-03 Get bucket information

```bash
oci os bucket get \
    --bucket-name homelab-tf-state \
    --profile <profile name> \
    --query 'data.{OCID: id, name: name, namespace: namespace}' \
    | jq
```

## 01-04 Get bucket content

```bash
oci os object list \
    --bucket-name homelab-tf-state \
    --namespace-name <bucket namespace> \
    --profile <profile name> \
    | jq
```

[Back](../README.md)
