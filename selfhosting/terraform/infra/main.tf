# data "oci_core_images" "ubuntu_minimal_x64" {
#   provider = oci.zulu

#   compartment_id = local.zulu.tenancy_ocid

#   display_name = "Canonical-Ubuntu-26.04-Minimal-2026.08.17-0"
# }

# data "oci_core_images" "ubuntu_minimal_arm" {
#   provider = oci.zulu

#   compartment_id = local.zulu.tenancy_ocid

#   display_name = "Canonical-Ubuntu-26.04-Minimal-aarch64-2026.08.17-0"
# }

# output "ubuntu_minimal_images" {
#   value = {
#     x64 = [
#       for image in data.oci_core_images.ubuntu_minimal_x64.images : {
#         id   = image.id
#         name = image.display_name
#       }
#     ]

#     arm = [
#       for image in data.oci_core_images.ubuntu_minimal_arm.images : {
#         id   = image.id
#         name = image.display_name
#       }
#     ]
#   }
# }

### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ###
### ----------------------------------------------------------------------- ###
### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ### ###

data "oci_identity_availability_domains" "delta" {
  provider       = oci.delta
  compartment_id = local.delta.tenancy_ocid
}

data "oci_identity_availability_domains" "zulu" {
  provider       = oci.zulu
  compartment_id = local.zulu.tenancy_ocid
}

locals {
  delta_last_ad = data.oci_identity_availability_domains.delta.availability_domains[
    length(data.oci_identity_availability_domains.delta.availability_domains) - 1
  ].name
  zulu_last_ad = data.oci_identity_availability_domains.zulu.availability_domains[
    length(data.oci_identity_availability_domains.zulu.availability_domains) - 1
  ].name
}

module "delta_compartment" {
  source = "./modules/oci_compartment"

  providers = {
    oci = oci.delta
  }

  tenancy_ocid = local.delta.tenancy_ocid
  name         = "selfhosting"
  description  = "Self Hosting"
}

module "zulu_compartment" {
  source = "./modules/oci_compartment"

  providers = {
    oci = oci.zulu
  }

  tenancy_ocid = local.zulu.tenancy_ocid
  name         = "selfhosting"
  description  = "Self Hosting"
}

module "delta_network" {
  source = "./modules/oci_network"

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id
  display_name   = "shnet"
}

module "zulu_network" {
  source = "./modules/oci_network"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  display_name   = "shnet"
}

module "delta_nsg" {
  source   = "./modules/oci_nsg"
  for_each = local.nsg

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id
  vcn_id         = module.delta_network.vcn_id

  display_name = each.key
  description  = each.value.description
  ingress      = each.value.ingress
}

module "zulu_nsg" {
  source   = "./modules/oci_nsg"
  for_each = local.nsg

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  vcn_id         = module.zulu_network.vcn_id

  display_name = each.key
  description  = each.value.description
  ingress      = each.value.ingress
}


module "delta_instances" {
  source = "./modules/oci_instance"

  for_each = local.instances.oci.delta

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id
  subnet_id      = module.delta_network.subnet_id

  nsg_ids = [
    for nsg in each.value.nsgs :
    module.delta_nsg[nsg].id
  ]

  availability_domain = local.delta_last_ad

  display_name  = "oscar-delta-${each.key}"
  shape         = each.value.shape
  ocpus         = each.value.ocpus
  memory_in_gbs = each.value.memory_in_gbs

  image_id       = each.value.image_id
  ssh_public_key = each.value.ssh_public_key

  freeform_tags = local.oci_freeform_tags.delta[each.key]
}

module "zulu_instances" {
  source = "./modules/oci_instance"

  for_each = local.instances.oci.zulu

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  subnet_id      = module.zulu_network.subnet_id

  nsg_ids = [
    for nsg in each.value.nsgs :
    module.zulu_nsg[nsg].id
  ]

  availability_domain = local.zulu_last_ad

  display_name = "oscar-zulu-${each.key}"

  shape         = each.value.shape
  ocpus         = each.value.ocpus
  memory_in_gbs = each.value.memory_in_gbs

  image_id       = each.value.image_id
  ssh_public_key = each.value.ssh_public_key

  freeform_tags = local.oci_freeform_tags.zulu[each.key]
}
