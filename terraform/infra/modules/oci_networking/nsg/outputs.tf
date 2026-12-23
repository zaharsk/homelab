output "id" {
  description = "OCID of the NSG"
  value       = oci_core_network_security_group.this.id
}

output "name" {
  description = "Display name of the NSG"
  value       = oci_core_network_security_group.this.display_name
}

output "vcn_id" {
  description = "OCID of the VCN"
  value       = oci_core_network_security_group.this.vcn_id
}

output "freeform_tags" {
  description = "Freeform tags assigned to the NSG"
  value       = oci_core_network_security_group.this.freeform_tags
}
