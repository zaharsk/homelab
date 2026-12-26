terraform {
  backend "oci" {
    # Required
    bucket    = "homelab-tf-state"
    namespace = "axnvuhmeh5mp"
    # Optional
    key                 = "hc_vault.tfstate"
    auth                = "SecurityToken"
    config_file_profile = "ZULU"
    region              = "eu-amsterdam-1"
  }
}
