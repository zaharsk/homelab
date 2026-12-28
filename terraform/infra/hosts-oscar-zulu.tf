################################################################################
####################    Compartment   ##########################################
################################################################################

locals {
  zulu_tenancy_ocid = regex(
    "(?m)^\\[ZULU\\][^\\[]*^tenancy\\s*=\\s*([^\\s#]+)",
    local.oci_config
  )[0]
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


################################################################################
####################    VCN   ##################################################
################################################################################

module "zulu_vcn" {
  source = "./modules/oci_networking/vcn"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id

  name       = "homelab-vcn"
  cidr_block = "10.26.0.0/16"
  dns_label  = "zuluhomelab"

  is_ipv6enabled = true

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}


################################################################################
####################    Internet Gateway (IGW)    ##############################
################################################################################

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


################################################################################
####################    Route Table   ##########################################
################################################################################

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
      description       = "Default IPv4 route to Internet Gateway"
    },
    {
      destination       = "::/0"
      destination_type  = "CIDR_BLOCK"
      network_entity_id = module.zulu_internet_gateway.id
      description       = "Default IPv6 route to Internet Gateway"
    }
  ]

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}


################################################################################
####################    Subnet    ##############################################
################################################################################

module "zulu_subnet" {
  source = "./modules/oci_networking/subnet"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id
  vcn_id         = module.zulu_vcn.id

  route_table_id = module.zulu_route_table.id
  vcn_cidr_block = module.zulu_vcn.cidr_block

  name      = "homelab-public-subnet"
  dns_label = "zulupub"

  prohibit_public_ip_on_vnic = false

  ipv6cidr_block = cidrsubnet(
    module.zulu_vcn.ipv6cidr_blocks[0],
    8,
    0
  )

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}


################################################################################
####################    Network Security Groups (NSG)   ########################
################################################################################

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


################################################################################
####################    OCI Compute   ##########################################
################################################################################

data "oci_identity_availability_domains" "zulu" {
  provider       = oci.zulu
  compartment_id = local.zulu_tenancy_ocid
}

locals {
  zulu_availability_domain = element(
    sort(data.oci_identity_availability_domains.zulu.availability_domains[*].name),
    length(data.oci_identity_availability_domains.zulu.availability_domains) - 1
  )
}

module "zulu_compute" {
  source   = "./modules/oci_compute"
  for_each = local.oscar_zulu_instances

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
    for name in each.value.nsgs :
    module.zulu_nsg[name].id
  ]

  groups = each.value.groups

  assign_public_ip = try(each.value.assign_public_ip, true)
  assign_ipv6ip    = try(each.value.assign_ipv6ip, true)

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


################################################################################
####################      Instances     ########################################
################################################################################

locals {
  oscar_zulu_instances = {
    alpha = {
      type                    = "A1"
      ocpus                   = 1
      memory_in_gbs           = 4
      boot_volume_size_in_gbs = 50

      nsgs = [
        "ssh",
        "tailscale"
      ]

      groups = [
        local.groups.k3s_cluster,
        local.groups.k3s_server,
        local.groups.k3s_traefik,
        local.groups.oscar,
        local.groups.oscar_zulu,
        local.groups.tailscale,
      ]
    }

    bravo = {
      type                    = "A1"
      ocpus                   = 1
      memory_in_gbs           = 4
      boot_volume_size_in_gbs = 50

      nsgs = [
        "ssh",
        "tailscale"
      ]

      groups = [
        local.groups.k3s_agent,
        local.groups.k3s_cluster,
        local.groups.oscar,
        local.groups.oscar_zulu,
        local.groups.tailscale,
      ]
    }
  }
}
