output "vault_id" {
  description = "OCID of the Vault."
  value       = oci_kms_vault.this.id
}

output "vault_name" {
  description = "Name of the Vault."
  value       = oci_kms_vault.this.display_name
}

output "vault_type" {
  description = "Type of the Vault."
  value       = oci_kms_vault.this.vault_type
}

output "vault_state" {
  description = "Lifecycle state of the Vault."
  value       = oci_kms_vault.this.state
}

output "management_endpoint" {
  description = "Vault management endpoint."
  value       = oci_kms_vault.this.management_endpoint
}

output "crypto_endpoint" {
  description = "Vault cryptographic endpoint."
  value       = oci_kms_vault.this.crypto_endpoint
}

output "key_id" {
  description = "OCID of the encryption key."
  value       = oci_kms_key.this.id
}

output "key_name" {
  description = "Name of the encryption key."
  value       = oci_kms_key.this.display_name
}

output "key_state" {
  description = "Lifecycle state of the encryption key."
  value       = oci_kms_key.this.state
}

output "secrets" {
  description = "Created secrets, indexed by secret name."

  value = {
    for name, secret in oci_vault_secret.this : name => {
      id    = secret.id
      name  = secret.secret_name
      state = secret.state
    }
  }
}
