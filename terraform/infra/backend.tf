terraform {
  backend "oci" {
    # Required
    bucket    = "homelab-tf-state"
    namespace = "axnvuhmeh5mp"
    # Optional
    key                 = "infra.tfstate"
    auth                = "APIKey"
    config_file_profile = "ZULU"
  }
}
