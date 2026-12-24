output "vault_id" {
  description = "OCID of the Vault"
  value       = oci_kms_vault.this.id
}

output "management_endpoint" {
  description = "Vault management endpoint"
  value       = oci_kms_vault.this.management_endpoint
}

output "crypto_endpoint" {
  description = "Vault cryptographic endpoint"
  value       = oci_kms_vault.this.crypto_endpoint
}

output "key_id" {
  description = "OCID of the master encryption key"
  value       = oci_kms_key.this.id
}

output "secrets" {
  description = "Managed Vault secrets"

  value = {
    for name, secret in oci_vault_secret.this :
    name => {
      id    = secret.id
      state = secret.state
    }
  }
}
