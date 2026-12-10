terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "9.14.0"
    }
  }
}

provider "oci" {
  alias            = "delta"
  tenancy_ocid     = local.delta.tenancy_ocid
  user_ocid        = local.delta.user_ocid
  fingerprint      = local.delta.fingerprint
  private_key_path = local.delta.private_key_path
  region           = local.delta.region
}

provider "oci" {
  alias            = "zulu"
  tenancy_ocid     = local.zulu.tenancy_ocid
  user_ocid        = local.zulu.user_ocid
  fingerprint      = local.zulu.fingerprint
  private_key_path = local.zulu.private_key_path
  region           = local.zulu.region
}
