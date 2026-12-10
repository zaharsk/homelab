locals {
  instances = {
    oci = {
      delta = {
        alpha = {
          shape    = "VM.Standard.A1.Flex"
          image_id = local.delta.ubuntu_images.arm

          ocpus                   = 1
          memory_in_gbs           = 4
          boot_volume_size_in_gbs = 50

          nsgs = [
            "SSH",
            "HTTP",
            "HTTPS"
          ]
          tags = {
            environment = "selfhosting"
            managed_by  = "terraform"
            ansible_groups = [
              "docker",
              "netbird",
              "oci"
            ]
          }

          ssh_public_key = local.ssh_keys.ubuntu
        }

        bravo = {
          shape    = "VM.Standard.A1.Flex"
          image_id = local.delta.ubuntu_images.arm

          ocpus                   = 1
          memory_in_gbs           = 4
          boot_volume_size_in_gbs = 50

          nsgs = [
            "SSH"
          ]
          tags = {
            environment = "selfhosting"
            managed_by  = "terraform"
            ansible_groups = [
              "netbird",
              "oci",
              "k3s_cluster",
              "k3s_agent",
            ]
          }

          ssh_public_key = local.ssh_keys.ubuntu
        }
      }

      zulu = {
        alpha = {
          shape    = "VM.Standard.A1.Flex"
          image_id = local.zulu.ubuntu_images.arm

          ocpus                   = 1
          memory_in_gbs           = 4
          boot_volume_size_in_gbs = 50

          nsgs = [
            "SSH"
          ]
          tags = {
            environment = "selfhosting"
            managed_by  = "terraform"
            ansible_groups = [
              "netbird",
              "oci",
              "k3s_cluster",
              "k3s_server",
            ]
          }

          ssh_public_key = local.ssh_keys.ubuntu
        }

        bravo = {
          shape    = "VM.Standard.A1.Flex"
          image_id = local.zulu.ubuntu_images.arm

          ocpus                   = 1
          memory_in_gbs           = 4
          boot_volume_size_in_gbs = 50

          nsgs = [
            "SSH"
          ]
          tags = {
            environment = "selfhosting"
            managed_by  = "terraform"
            ansible_groups = [
              "netbird",
              "oci",
              "k3s_cluster",
              "k3s_agent",
            ]
          }

          ssh_public_key = local.ssh_keys.ubuntu
        }
      }
    }
  }
}
