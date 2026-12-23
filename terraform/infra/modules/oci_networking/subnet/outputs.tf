output "id" {
  description = "OCID of the subnet"
  value       = oci_core_subnet.this.id
}

output "name" {
  description = "Display name of the subnet"
  value       = oci_core_subnet.this.display_name
}

output "cidr_block" {
  description = "CIDR block of the subnet"
  value       = oci_core_subnet.this.cidr_block
}

output "vcn_id" {
  description = "OCID of the VCN"
  value       = oci_core_subnet.this.vcn_id
}

output "route_table_id" {
  description = "OCID of the assigned route table"
  value       = oci_core_subnet.this.route_table_id
}

output "prohibit_public_ip_on_vnic" {
  description = "Whether public IP addresses are prohibited"
  value       = oci_core_subnet.this.prohibit_public_ip_on_vnic
}

output "freeform_tags" {
  description = "Freeform tags assigned to the subnet"
  value       = oci_core_subnet.this.freeform_tags
}
