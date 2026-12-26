################################################################################
####################    OCI Vault    ###########################################
################################################################################

locals {
  delta_vault_secrets = toset([])

  delta_iam_dynamic_group_hosts = toset([
    "bravo"
  ])
}


module "delta_vault" {
  source = "./modules/oci_vault"

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id

  vault_name = "homelab-secrets"
  key_name   = "homelab-secrets-key"

  secret_names = local.delta_vault_secrets

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}


################################################################################
####################    Dynamic Group    #######################################
################################################################################

resource "oci_identity_dynamic_group" "delta_compute" {
  count    = length(local.delta_iam_dynamic_group_hosts) > 0 ? 1 : 0
  provider = oci.delta

  compartment_id = local.delta_tenancy_ocid

  name        = "homelab-compute-instances"
  description = "Groups selected Homelab Compute instances for centralized OCI IAM access management."

  matching_rule = "ANY {${join(", ", [
    for host in local.delta_iam_dynamic_group_hosts :
    "ALL {resource.type = 'instance', resource.id = '${module.delta_compute[host].id}'}"
  ])}}"
}


################################################################################
####################    IAM Policy    ##########################################
################################################################################

resource "oci_identity_policy" "delta_compute" {
  count    = length(local.delta_iam_dynamic_group_hosts) > 0 ? 1 : 0
  provider = oci.delta

  compartment_id = local.delta_tenancy_ocid

  name        = "homelab-compute-access"
  description = "Grants selected Homelab Compute instances permission to use the designated OCI KMS keys."

  statements = [
    "Allow dynamic-group ${oci_identity_dynamic_group.delta_compute[0].name} to use keys in compartment homelab where target.key.id = '${module.delta_vault.key_id}'"
  ]
}
