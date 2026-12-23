resource "oci_core_subnet" "this" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id

  display_name = var.name
  cidr_block   = cidrsubnet(var.vcn_cidr_block, 8, 1)
  dns_label    = var.dns_label

  ipv6cidr_block = var.ipv6cidr_block

  route_table_id             = var.route_table_id
  prohibit_public_ip_on_vnic = var.prohibit_public_ip_on_vnic

  freeform_tags = var.freeform_tags
}
