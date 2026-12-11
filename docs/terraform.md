[Main](../README.md)

## 02 Hashicorp Terraform

### 02-01 Backend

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

[Main](../README.md)
