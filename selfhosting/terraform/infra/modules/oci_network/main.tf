resource "oci_core_vcn" "this" {
  compartment_id = var.compartment_id

  cidr_blocks  = [var.vcn_cidr]
  display_name = "${var.display_name}-vcn"
  dns_label    = "${var.display_name}vcn"
}

resource "oci_core_internet_gateway" "this" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id

  enabled      = true
  display_name = "${var.display_name}-igw"
}

resource "oci_core_route_table" "this" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id

  display_name = "${var.display_name}-public-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.this.id
  }
}

resource "oci_core_subnet" "this" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.this.id
  route_table_id = oci_core_route_table.this.id

  cidr_block   = var.subnet_cidr
  display_name = "${var.display_name}-subnet"
  dns_label    = "${var.display_name}sn"
}

# resource "oci_core_network_security_group" "ssh" {
#   compartment_id = var.compartment_id
#   vcn_id         = oci_core_vcn.this.id

#   display_name = "ssh"
# }

# resource "oci_core_network_security_group_security_rule" "ssh_ingress" {
#   network_security_group_id = oci_core_network_security_group.ssh.id

#   direction   = "INGRESS"
#   protocol    = "6"
#   source_type = "CIDR_BLOCK"
#   source      = "0.0.0.0/0"

#   tcp_options {
#     destination_port_range {
#       min = 2528
#       max = 2528
#     }
#   }
# }
