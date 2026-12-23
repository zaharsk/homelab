resource "oci_core_internet_gateway" "this" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id

  display_name = var.name
  enabled      = var.enabled

  freeform_tags = var.freeform_tags
}
