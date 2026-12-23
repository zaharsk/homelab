output "id" {
  description = "OCID of the VCN"
  value       = oci_core_vcn.this.id
}

output "name" {
  description = "Display name of the VCN"
  value       = oci_core_vcn.this.display_name
}

output "cidr_block" {
  description = "IPv4 CIDR block of the VCN"
  value       = oci_core_vcn.this.cidr_block
}

output "ipv6cidr_blocks" {
  description = "IPv6 CIDR blocks assigned to the VCN"
  value       = oci_core_vcn.this.ipv6cidr_blocks
}

output "default_route_table_id" {
  description = "OCID of the default route table"
  value       = oci_core_vcn.this.default_route_table_id
}

output "default_security_list_id" {
  description = "OCID of the default security list"
  value       = oci_core_vcn.this.default_security_list_id
}

output "default_dhcp_options_id" {
  description = "OCID of the default DHCP options"
  value       = oci_core_vcn.this.default_dhcp_options_id
}

output "state" {
  description = "Lifecycle state of the VCN"
  value       = oci_core_vcn.this.state
}

output "freeform_tags" {
  description = "Freeform tags assigned to the VCN"
  value       = oci_core_vcn.this.freeform_tags
}
