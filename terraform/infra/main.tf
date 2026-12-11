### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Compartment
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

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

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### VCN
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###


module "delta_vcn" {
  source = "./modules/oci_networking/vcn"

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id

  name       = "homelab-vcn"
  cidr_block = "10.10.0.0/16"
  dns_label  = "deltahomelab"

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_vcn" {
  source = "./modules/oci_networking/vcn"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id

  name       = "homelab-vcn"
  cidr_block = "10.20.0.0/16"
  dns_label  = "zuluhomelab"

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}
