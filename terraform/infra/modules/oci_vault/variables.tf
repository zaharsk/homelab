variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "vault_name" {
  description = "Display name of the Vault"
  type        = string
}

variable "key_name" {
  description = "Display name of the encryption key"
  type        = string
}

variable "secret_names" {
  description = "Names of secrets managed by Terraform"
  type        = set(string)
  default     = []
}

variable "freeform_tags" {
  description = "Freeform tags applied to all resources"
  type        = map(string)
  default     = {}
}

variable "vault_type" {
  description = "OCI Vault type"
  type        = string
  default     = "DEFAULT"
}

variable "key_protection_mode" {
  description = "Encryption key protection mode"
  type        = string
  default     = "SOFTWARE"

  validation {
    condition = contains(
      ["HSM", "SOFTWARE"],
      var.key_protection_mode
    )
    error_message = "Protection mode must be HSM or SOFTWARE."
  }
}
