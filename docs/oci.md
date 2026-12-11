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

[Back](../README.md)
