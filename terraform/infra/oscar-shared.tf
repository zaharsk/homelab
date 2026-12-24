locals {
  oci_config = file(pathexpand("~/.oci/config"))

  common_tags = {
    Project     = "homelab"
    Environment = "homelab"
    ManagedBy   = "terraform"
  }

  account_tags = {
    delta = {
      Account = "delta"
    }
    zulu = {
      Account = "zulu"
    }
  }

  ubuntu_user_ssh_keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPf1eBQZohkDZK6yT0k4MOOa56AT3zNsEOLMrpGlrFuy ubuntu@selfhosting"
  ]

  oci_compute_types = {
    A1 = {
      shape = "VM.Standard.A1.Flex"

      image_ocids = {
        delta = "ocid1.image.oc1.eu-frankfurt-1.aaaaaaaajaghw334hsp2tdpln4iz2cxxugc7umhdfbzuuz5cmiwrruypc74a"
        zulu  = "ocid1.image.oc1.eu-amsterdam-1.aaaaaaaafrnr2gqspx73c7ggho7oyw7d5ga5ooqd26vlkqsxtwktq7sv5ona"
      }
    }

    E2 = {
      shape = "VM.Standard.E2.1.Micro"

      image_ocids = {
        delta = "ocid1.image.oc1.eu-frankfurt-1.aaaaaaaa4ypfpfiyiipc4ruhign4dn7da6vsxr5ippirynajclxnsqvmxqxq"
        zulu  = "ocid1.image.oc1.eu-amsterdam-1.aaaaaaaa6667cafsexbbwkp4pgvscbd22tqdjcxaqehygxjx3j6x3u2gwfsa"
      }
    }
  }


  nsg_protocol = {
    all     = "all"
    icmp    = "1"
    tcp     = "6"
    udp     = "17"
    icmp_v6 = "58"
  }

  nsgs = {
    ssh = {
      name = "homelab-ssh"

      ingress_rules = [
        # IPv4 SSH
        {
          protocol    = local.nsg_protocol.tcp
          source_type = "CIDR_BLOCK"
          source      = "0.0.0.0/0"

          tcp_options = {
            min = 2528
            max = 2528
          }
        },

        # IPv6 SSH
        {
          protocol    = local.nsg_protocol.tcp
          source_type = "CIDR_BLOCK"
          source      = "::/0"

          tcp_options = {
            min = 2528
            max = 2528
          }
        }
      ]

      egress_rules = [
        # IPv4 outbound
        {
          protocol    = local.nsg_protocol.all
          destination = "0.0.0.0/0"
        },

        # IPv6 outbound
        {
          protocol    = local.nsg_protocol.all
          destination = "::/0"
        }
      ]
    }

    http = {
      name = "HTTP"

      ingress_rules = [
        # IPv4 HTTP
        {
          protocol    = local.nsg_protocol.tcp
          source_type = "CIDR_BLOCK"
          source      = "0.0.0.0/0"

          tcp_options = {
            min = 80
            max = 80
          }
        },

        # IPv6 HTTP
        {
          protocol    = local.nsg_protocol.tcp
          source_type = "CIDR_BLOCK"
          source      = "::/0"

          tcp_options = {
            min = 80
            max = 80
          }
        }
      ]

      egress_rules = [
        # IPv4 outbound
        {
          protocol    = local.nsg_protocol.all
          destination = "0.0.0.0/0"
        },

        # IPv6 outbound
        {
          protocol    = local.nsg_protocol.all
          destination = "::/0"
        }
      ]
    }

    # https://tailscale.com/docs/install/cloud/oracle-cloud#step-2-allow-udp-port-41641
    tailscale = {
      name = "Tailscale"

      ingress_rules = [
        # IPv4 HTTP
        {
          protocol    = local.nsg_protocol.udp
          source_type = "CIDR_BLOCK"
          source      = "0.0.0.0/0"

          udp_options = {
            min = 41641
            max = 41641
          }
        },

        # IPv6 HTTP
        {
          protocol    = local.nsg_protocol.udp
          source_type = "CIDR_BLOCK"
          source      = "::/0"

          udp_options = {
            min = 41641
            max = 41641
          }
        }
      ]

      egress_rules = [
        # IPv4 outbound
        {
          protocol    = local.nsg_protocol.all
          destination = "0.0.0.0/0"
        },

        # IPv6 outbound
        {
          protocol    = local.nsg_protocol.all
          destination = "::/0"
        }
      ]
    }
  }

  delta_nsgs = local.nsgs
  zulu_nsgs  = local.nsgs
}
