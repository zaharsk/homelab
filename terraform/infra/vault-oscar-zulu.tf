################################################################################
####################    OCI Vault    ###########################################
################################################################################

locals {
  zulu_vault_secrets = toset([
    "k3s-token",
    "tailscale-auth-key",
    "ubuntu-authorized-key",
    "vault-root-token"
  ])

  zulu_iam_dynamic_group_hosts = toset([])
}


module "zulu_vault" {
  source = "./modules/oci_vault"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id

  vault_name = "homelab-secrets"
  key_name   = "homelab-secrets-key"

  secret_names = local.zulu_vault_secrets

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}


################################################################################
####################    Dynamic Group    #######################################
################################################################################

resource "oci_identity_dynamic_group" "zulu_compute" {
  count    = length(local.zulu_iam_dynamic_group_hosts) > 0 ? 1 : 0
  provider = oci.zulu

  compartment_id = local.zulu_tenancy_ocid

  name        = "homelab-compute-instances"
  description = "Groups selected Homelab Compute instances for centralized OCI IAM access management."

  matching_rule = "ANY {${join(", ", [
    for host in local.zulu_iam_dynamic_group_hosts :
    "ALL {instance.id = '${module.zulu_compute[host].id}'}"
  ])}}"
}


################################################################################
####################    IAM Policy    ##########################################
################################################################################

resource "oci_identity_policy" "zulu_compute" {
  count    = length(local.zulu_iam_dynamic_group_hosts) > 0 ? 1 : 0
  provider = oci.zulu

  compartment_id = local.zulu_tenancy_ocid

  name        = "homelab-compute-access"
  description = "Grants selected Homelab Compute instances permission to use the designated OCI KMS keys."

  statements = [
    "Allow dynamic-group ${oci_identity_dynamic_group.zulu_compute[0].name} to use keys in compartment homelab where target.key.id = '${module.zulu_vault.key_id}'"
  ]
}
