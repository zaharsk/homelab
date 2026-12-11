output "id" {
  description = "OCID of the created compartment"
  value       = oci_identity_compartment.this.id
}

output "name" {
  description = "Name of the created compartment"
  value       = oci_identity_compartment.this.name
}

output "freeform_tags" {
  description = "Freeform tags assigned to the compartment"
  value       = oci_identity_compartment.this.freeform_tags
}

output "state" {
  description = "Lifecycle state of the compartment"
  value       = oci_identity_compartment.this.state
}
