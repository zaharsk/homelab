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

  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
  ### OCI Compute
  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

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

  oci_instances = {
    delta = {
      alpha = {
        type                    = "A1"
        ocpus                   = 1
        memory_in_gbs           = 4
        boot_volume_size_in_gbs = 50

        nsgs = [
          "ssh"
        ]
        groups = [
          "docker",
          "netbird",
          "oci"
        ]
      }

      bravo = {
        type                    = "A1"
        ocpus                   = 1
        memory_in_gbs           = 4
        boot_volume_size_in_gbs = 50

        nsgs = [
          "ssh"
        ]
        groups = [
          "k3s_cluster",
          "k3s_agent",
          "netbird",
          "oci"
        ]
      }

      # charlie = {
      #   type                    = "E2"
      #   boot_volume_size_in_gbs = 50

      #   nsgs = [
      #     "ssh"
      #   ]
      #   groups = [
      #     "netbird",
      #     "oci"
      #   ]
      # }
    }

    zulu = {
      alpha = {
        type                    = "A1"
        ocpus                   = 1
        memory_in_gbs           = 4
        boot_volume_size_in_gbs = 50

        nsgs = [
          "ssh"
        ]
        groups = [
          "argocd",
          "k3s_cluster",
          "k3s_server",
          "netbird",
          "netbird_no_firewall",
          "oci",
          "traefik"
        ]
      }

      bravo = {
        type                    = "A1"
        ocpus                   = 1
        memory_in_gbs           = 4
        boot_volume_size_in_gbs = 50

        nsgs = [
          "ssh"
        ]
        groups = [
          "k3s_cluster",
          "k3s_agent",
          "netbird",
          "oci"
        ]
      }

      # charlie = {
      #   type                    = "E2"
      #   boot_volume_size_in_gbs = 50

      #   nsgs = [
      #     "ssh"
      #   ]
      #   groups = [
      #     "netbird",
      #     "oci"
      #   ]
      # }
    }
  }

  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
  ### OCI Vault
  ### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

  vault_secrets = {
    delta = toset([

    ])

    zulu = toset([
      "cloudflare-api-token",
      "k3s-cluster-token",
      "netbird_setup_key",
      "ubuntu-user-ssh-key",
      "vault-root-token"
    ])
  }
}
