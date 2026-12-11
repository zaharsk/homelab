### === ### === ###
### Compartment
### === ### === ###

module "delta_compartment" {
  source = "./modules/oci_compartment"

  providers = {
    oci = oci.delta
  }

  parent_compartment_id = local.delta_tenancy_ocid

  name        = "homelab"
  description = "Homelab infrastructure"

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_compartment" {
  source = "./modules/oci_compartment"

  providers = {
    oci = oci.zulu
  }

  parent_compartment_id = local.zulu_tenancy_ocid

  name        = "homelab"
  description = "Homelab infrastructure"

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}
