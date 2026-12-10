# data "oci_core_images" "ubuntu_minimal_x64" {
#   provider = oci.delta

#   compartment_id = oci_identity_compartment.selfhosting.id

#   display_name = "Canonical-Ubuntu-26.04-Minimal-2026.08.17-0"
# }

# data "oci_core_images" "ubuntu_minimal_arm" {
#   provider = oci.delta

#   compartment_id = oci_identity_compartment.selfhosting.id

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


# resource "oci_core_vcn" "selfhosting_vcn" {
#   provider       = oci.delta
#   compartment_id = oci_identity_compartment.selfhosting.id

#   cidr_blocks  = ["10.0.0.0/16"]
#   display_name = "selfhosting-vcn"
#   dns_label    = "selfhostingvcn"
#   # is_ipv6enabled = true
#   #   freeform_tags = {
#   #     managed-by = "opentofu"
#   #     project    = "homelab"
#   #   }
# }

# resource "oci_core_internet_gateway" "selfhosting_igw" {
#   provider       = oci.delta
#   compartment_id = oci_identity_compartment.selfhosting.id

#   vcn_id       = oci_core_vcn.selfhosting_vcn.id
#   enabled      = true
#   display_name = "selfhosting-igw"
#   # freeform_tags = {
#   #   managed-by = "opentofu"
#   #   project    = "homelab"
#   # }
# }

# resource "oci_core_route_table" "selfhosting_rt" {
#   provider       = oci.delta
#   compartment_id = oci_identity_compartment.selfhosting.id
#   vcn_id         = oci_core_vcn.selfhosting_vcn.id

#   display_name = "selfhosting-public-rt"
#   route_rules {
#     destination       = "0.0.0.0/0"
#     destination_type  = "CIDR_BLOCK"
#     network_entity_id = oci_core_internet_gateway.selfhosting_igw.id ## OCI IGW ID
#   }
#   # freeform_tags = {
#   #   managed-by = "opentofu"
#   #   project    = "homelab"
#   # }
# }

# # resource "oci_core_default_security_list" "selfhosting-default-sl" {
# #   provider = oci.delta

# #   manage_default_resource_id = oci_core_vcn.selfhosting_vcn.default_security_list_id

# #   display_name = "selfhosting-default-sl"

# #   # Разрешаем исходящий IPv4-трафик.
# #   egress_security_rules {
# #     destination = "0.0.0.0/0"
# #     protocol    = "all"
# #   }

# #   # Разрешаем ICMP для диагностики сети.
# #   ingress_security_rules {
# #     protocol = "1"
# #     source   = "10.0.0.0/16"

# #     icmp_options {
# #       type = 3
# #     }
# #   }
# # }

# resource "oci_core_subnet" "selfhosting_sn" {
#   provider       = oci.delta
#   compartment_id = oci_identity_compartment.selfhosting.id
#   vcn_id         = oci_core_vcn.selfhosting_vcn.id
#   route_table_id = oci_core_route_table.selfhosting_rt.id

#   cidr_block   = "10.0.1.0/24"
#   display_name = "selfhosting-subnet"
#   dns_label    = "selfhostingsn"
#   # security_list_ids = [
#   #   oci_core_vcn.selfhosting_vcn.default_security_list_id
#   # ]
#   # freeform_tags = {
#   #   managed-by = "opentofu"
#   #   project    = "homelab"
#   # }
# }

# resource "oci_core_network_security_group" "ssh" {
#   provider       = oci.delta
#   compartment_id = oci_identity_compartment.selfhosting.id
#   vcn_id         = oci_core_vcn.selfhosting_vcn.id

#   display_name = "ssh"

#   # freeform_tags = {
#   #   managed-by = "opentofu"
#   #   project    = "homelab"
#   # }
# }

# resource "oci_core_network_security_group_security_rule" "ssh_ingress" {
#   provider = oci.delta

#   network_security_group_id = oci_core_network_security_group.ssh.id

#   direction = "INGRESS"

#   protocol = 6 # TCP

#   source_type = "CIDR_BLOCK"
#   source      = "0.0.0.0/0"

#   tcp_options {
#     destination_port_range {
#       min = 2528
#       max = 2528
#     }
#   }
# }

# data "oci_identity_availability_domains" "ads" {
#   provider       = oci.delta
#   compartment_id = oci_identity_compartment.selfhosting.id
# }

# locals {
#   last_ad = data.oci_identity_availability_domains.ads.availability_domains[
#     length(data.oci_identity_availability_domains.ads.availability_domains) - 1
#   ].name
# }

# resource "oci_core_instance" "alpha" {
#   provider            = oci.delta
#   compartment_id      = oci_identity_compartment.selfhosting.id
#   availability_domain = local.last_ad

#   agent_config {
#     are_all_plugins_disabled = true
#     is_management_disabled   = true
#     is_monitoring_disabled   = true
#   }

#   create_vnic_details {
#     # assign_ipv6ip    = true
#     assign_public_ip = true
#     display_name     = "alpha"
#     hostname_label   = "alpha"
#     subnet_id        = oci_core_subnet.selfhosting_sn.id
#     nsg_ids = [
#       oci_core_network_security_group.ssh.id
#     ]
#   }

#   display_name = "alpha"
#   metadata = {
#     ssh_authorized_keys = file(pathexpand("./authorized_key.pub"))
#   }

#   shape = "VM.Standard.A1.Flex"
#   # shape = "VM.Standard.E2.1.Micro"

#   shape_config {
#     ocpus         = 2
#     memory_in_gbs = 8
#   }

#   source_details {
#     source_id   = local.delta.ubuntu_images.a1
#     source_type = "image"
#   }

#   # freeform_tags = {
#   #   managed-by = "opentofu"
#   #   project    = "homelab"
#   #   groups     = jsonencode(each.value.groups)
#   # }
# }

# output "public_ips" {
#   description = "Public IP address of the instance"
#   value = {
#     alpha : oci_core_instance.alpha.public_ip
#   }
# }
