locals {
  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
  ### OCI Creds
  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

  oci_config = file(pathexpand("~/.oci/config"))

  delta_tenancy_ocid = regex(
    "(?m)^\\[DELTA\\][^\\[]*^tenancy\\s*=\\s*([^\\s#]+)",
    local.oci_config
  )[0]

  zulu_tenancy_ocid = regex(
    "(?m)^\\[ZULU\\][^\\[]*^tenancy\\s*=\\s*([^\\s#]+)",
    local.oci_config
  )[0]

  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
  ### Tags
  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

  common_tags = {
    Environment = "homelab"
    ManagedBy   = "terraform"
    Project     = "homelab"
  }

  account_tags = {
    delta = {
      Account = "delta"
    }

    zulu = {
      Account = "zulu"
    }
  }
}
