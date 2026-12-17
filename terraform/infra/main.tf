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
  cidr_block = "10.4.0.0/16" # Second octet is a number of letter in account name: Delta -> D -> 4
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
  cidr_block = "10.26.0.0/16" # Second octet is a number of letter in account name: Zulu -> Z -> 26
  dns_label  = "zuluhomelab"

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Internet Gateway (IGW)
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

module "delta_internet_gateway" {
  source = "./modules/oci_networking/internet-gateway"

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id
  vcn_id         = module.delta_vcn.id

  name    = "homelab-igw"
  enabled = true

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_internet_gateway" {
  source = "./modules/oci_networking/internet-gateway"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  vcn_id         = module.zulu_vcn.id

  name    = "homelab-igw"
  enabled = true

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Route Table
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###


module "delta_route_table" {
  source = "./modules/oci_networking/route-table"

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id
  vcn_id         = module.delta_vcn.id


  name = "homelab-public-rt"

  route_rules = [
    {
      destination       = "0.0.0.0/0"
      destination_type  = "CIDR_BLOCK"
      network_entity_id = module.delta_internet_gateway.id
      description       = "Default route to Internet Gateway"
    }
  ]

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_route_table" {
  source = "./modules/oci_networking/route-table"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  vcn_id         = module.zulu_vcn.id

  name = "homelab-public-rt"

  route_rules = [
    {
      destination       = "0.0.0.0/0"
      destination_type  = "CIDR_BLOCK"
      network_entity_id = module.zulu_internet_gateway.id
      description       = "Default route to Internet Gateway"
    }
  ]

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Subnet
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

module "delta_subnet" {
  source = "./modules/oci_networking/subnet"

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id
  vcn_id         = module.delta_vcn.id


  route_table_id = module.delta_route_table.id
  vcn_cidr_block = module.delta_vcn.cidr_block
  name           = "homelab-public-subnet"
  dns_label      = "deltapub"

  prohibit_public_ip_on_vnic = false

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_subnet" {
  source = "./modules/oci_networking/subnet"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  vcn_id         = module.zulu_vcn.id

  route_table_id = module.zulu_route_table.id
  vcn_cidr_block = module.zulu_vcn.cidr_block
  name           = "homelab-public-subnet"
  dns_label      = "zulupub"

  prohibit_public_ip_on_vnic = false

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Network Security Groups (NSG)
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

module "delta_nsg" {
  source   = "./modules/oci_networking/nsg"
  for_each = local.delta_nsgs

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id
  vcn_id         = module.delta_vcn.id

  name          = each.value.name
  ingress_rules = each.value.ingress_rules
  egress_rules  = each.value.egress_rules

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_nsg" {
  source   = "./modules/oci_networking/nsg"
  for_each = local.zulu_nsgs

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  vcn_id         = module.zulu_vcn.id

  name          = each.value.name
  ingress_rules = each.value.ingress_rules
  egress_rules  = each.value.egress_rules

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### OCI Compute
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

data "oci_identity_availability_domains" "delta" {
  provider       = oci.delta
  compartment_id = local.delta_tenancy_ocid
}

data "oci_identity_availability_domains" "zulu" {
  provider       = oci.zulu
  compartment_id = local.zulu_tenancy_ocid
}

locals {
  delta_availability_domain = element(
    sort(data.oci_identity_availability_domains.delta.availability_domains[*].name),
    length(data.oci_identity_availability_domains.delta.availability_domains) - 1
  )

  zulu_availability_domain = element(
    sort(data.oci_identity_availability_domains.zulu.availability_domains[*].name),
    length(data.oci_identity_availability_domains.zulu.availability_domains) - 1
  )
}

module "delta_compute" {
  source   = "./modules/oci_compute"
  for_each = local.oci_instances.delta

  providers = {
    oci = oci.delta
  }

  account       = "delta"
  instance_name = each.key

  compartment_id      = module.delta_compartment.id
  availability_domain = local.delta_availability_domain

  shape = local.oci_compute_types[each.value.type].shape

  image_id = local.oci_compute_types[each.value.type].image_ocids.delta

  boot_volume_size_in_gbs = each.value.boot_volume_size_in_gbs

  subnet_id = module.delta_subnet.id

  nsg_ids = [
    for name in each.value.nsgs : module.delta_nsg[name].id
  ]

  groups = each.value.groups

  assign_public_ip = try(each.value.assign_public_ip, true)

  shape_config = each.value.type == "A1" ? {
    ocpus         = each.value.ocpus
    memory_in_gbs = each.value.memory_in_gbs
  } : null

  metadata = {
    ssh_authorized_keys = "${join("\n", local.ubuntu_user_ssh_keys)}\n"
  }

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_compute" {
  source   = "./modules/oci_compute"
  for_each = local.oci_instances.zulu

  providers = {
    oci = oci.zulu
  }

  account       = "zulu"
  instance_name = each.key

  compartment_id      = module.zulu_compartment.id
  availability_domain = local.zulu_availability_domain

  shape = local.oci_compute_types[each.value.type].shape

  image_id = local.oci_compute_types[each.value.type].image_ocids.zulu

  boot_volume_size_in_gbs = each.value.boot_volume_size_in_gbs

  subnet_id = module.zulu_subnet.id

  nsg_ids = [
    for name in each.value.nsgs : module.zulu_nsg[name].id
  ]

  groups = each.value.groups

  assign_public_ip = try(each.value.assign_public_ip, true)

  shape_config = each.value.type == "A1" ? {
    ocpus         = each.value.ocpus
    memory_in_gbs = each.value.memory_in_gbs
  } : null

  metadata = {
    ssh_authorized_keys = "${join("\n", local.ubuntu_user_ssh_keys)}\n"
  }

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### OCI Vault
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

module "delta_vault" {
  source = "./modules/oci_vault"

  providers = {
    oci = oci.delta
  }

  compartment_id = module.delta_compartment.id

  vault_name = "homelab-secrets"
  vault_type = "DEFAULT"

  key_name = "homelab-secrets-key"

  secret_names = local.vault_secrets.delta

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}

module "zulu_vault" {
  source = "./modules/oci_vault"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id

  vault_name = "homelab-secrets"
  vault_type = "DEFAULT"

  key_name = "homelab-secrets-key"

  secret_names = local.vault_secrets.zulu

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### HashiCorp Vault Auto Unseal
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

module "delta_vault_autounseal" {
  source = "./modules/oci_vault_autounseal"

  providers = {
    oci = oci.delta
  }

  tenancy_ocid = local.delta_tenancy_ocid

  instance_ocid = module.delta_compute["alpha"].id

  key_compartment_id = module.delta_compartment.id
  key_id             = module.delta_vault.key_id

  name = "homelab-vault-autounseal"

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.delta
  )
}
