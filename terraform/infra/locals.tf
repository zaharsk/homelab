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

  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
  ### Network Security Groups (NSG)
  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

  nsg_protocol = {
    "icmp"    = "1"
    "tcp"     = "6"
    "udp"     = "17"
    "icmp_v6" = "58"
  }

  nsgs = {
    ssh = {
      name = "homelab-ssh"

      ingress_rules = [
        {
          protocol    = local.nsg_protocol.tcp
          source_type = "CIDR_BLOCK"
          source      = "0.0.0.0/0"

          tcp_options = {
            min = 2528
            max = 2528
          }
        }
      ]

      egress_rules = [
        {
          protocol    = "all"
          destination = "0.0.0.0/0"
        }
      ]
    }
  }

  delta_nsgs = local.nsgs
  zulu_nsgs  = local.nsgs
}


