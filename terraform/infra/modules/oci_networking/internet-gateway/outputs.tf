output "id" {
  description = "OCID of the Internet Gateway"
  value       = oci_core_internet_gateway.this.id
}

output "name" {
  description = "Display name of the Internet Gateway"
  value       = oci_core_internet_gateway.this.display_name
}

output "enabled" {
  description = "Whether the Internet Gateway is enabled"
  value       = oci_core_internet_gateway.this.enabled
}

output "state" {
  description = "Lifecycle state of the Internet Gateway"
  value       = oci_core_internet_gateway.this.state
}

output "freeform_tags" {
  description = "Freeform tags assigned to the Internet Gateway"
  value       = oci_core_internet_gateway.this.freeform_tags
}
