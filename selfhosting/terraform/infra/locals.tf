locals {
  delta = {
    tenancy_ocid     = "ocid1.tenancy.oc1..aaaaaaaat5rgtqut7hljj2p7qsl5uedmiiyfjifmvdvfo4ucb2hfdsnmmoqa"
    user_ocid        = "ocid1.user.oc1..aaaaaaaatjksycklrkys7qyn6fyhmestzxlhg5zubgcqsdeiccjn5sybbkua"
    fingerprint      = "f2:da:31:49:27:40:92:08:bb:4f:ec:45:c5:79:45:42"
    private_key_path = "../../keys/oci_delta.pem"
    region           = "eu-frankfurt-1"
    # https://docs.oracle.com/en-us/iaas/images/ubuntu-2404/index.htm
    ubuntu_images = {
      # Canonical-Ubuntu-24.04-Minimal-2026.09.18-0
      x86 = "ocid1.image.oc1.eu-frankfurt-1.aaaaaaaa4ypfpfiyiipc4ruhign4dn7da6vsxr5ippirynajclxnsqvmxqxq"
      # Canonical-Ubuntu-24.04-Minimal-aarch64-2026.09.18-0
      arm = "ocid1.image.oc1.eu-frankfurt-1.aaaaaaaajaghw334hsp2tdpln4iz2cxxugc7umhdfbzuuz5cmiwrruypc74a"
    }
  }

  zulu = {
    tenancy_ocid     = "ocid1.tenancy.oc1..aaaaaaaalyrs2x2bpwsll4spy5bs2nkm6kxm47p76vdo5bfnv4taeicrmrua"
    user_ocid        = "ocid1.user.oc1..aaaaaaaap4gw24d4atuviywztxveyh7i747j62353uekjjv3md7l7reqrj7q"
    fingerprint      = "7f:43:20:ca:1e:df:a3:b3:aa:56:d9:78:e3:61:57:9d"
    private_key_path = "../../keys/oci_zulu.pem"
    region           = "eu-amsterdam-1"
    # https://docs.oracle.com/en-us/iaas/images/ubuntu-2404/index.htm
    ubuntu_images = {
      # Canonical-Ubuntu-24.04-Minimal-2026.09.18-0
      x86 = "ocid1.image.oc1.eu-amsterdam-1.aaaaaaaa6667cafsexbbwkp4pgvscbd22tqdjcxaqehygxjx3j6x3u2gwfsa"
      # Canonical-Ubuntu-24.04-Minimal-aarch64-2026.09.18-0
      arm = "ocid1.image.oc1.eu-amsterdam-1.aaaaaaaafrnr2gqspx73c7ggho7oyw7d5ga5ooqd26vlkqsxtwktq7sv5ona"
    }
  }

  project_root = abspath("${path.root}/../..")

  ssh_keys = {
    ubuntu = file("${local.project_root}/keys/ubuntu_authorized_key.pub")
  }

  oci_freeform_tags = {
    for account, instances in local.instances.oci :
    account => {
      for name, instance in instances :
      name => merge(
        {
          for key, value in instance.tags :
          key => value
          if key != "ansible_groups"
        },
        {
          ansible_groups = join(",", instance.tags.ansible_groups)
        }
      )
    }
  }
}
