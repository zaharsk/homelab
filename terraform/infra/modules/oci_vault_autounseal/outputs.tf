output "dynamic_group_id" {
  description = "OCID of the Vault Dynamic Group."
  value       = oci_identity_dynamic_group.this.id
}

output "dynamic_group_name" {
  description = "Name of the Vault Dynamic Group."
  value       = oci_identity_dynamic_group.this.name
}

output "policy_id" {
  description = "OCID of the KMS access policy."
  value       = oci_identity_policy.this.id
}

output "policy_name" {
  description = "Name of the KMS access policy."
  value       = oci_identity_policy.this.name
}
