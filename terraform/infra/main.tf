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
