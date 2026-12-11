output "id" {
  description = "OCID of the route table"
  value       = oci_core_route_table.this.id
}

output "name" {
  description = "Display name of the route table"
  value       = oci_core_route_table.this.display_name
}

output "vcn_id" {
  description = "OCID of the associated VCN"
  value       = oci_core_route_table.this.vcn_id
}

output "freeform_tags" {
  description = "Freeform tags assigned to the route table"
  value       = oci_core_route_table.this.freeform_tags
}
