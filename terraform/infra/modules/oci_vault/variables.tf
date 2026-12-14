variable "compartment_id" {
  description = "OCID of the compartment where the Vault and secrets will be created."
  type        = string
}

variable "vault_name" {
  description = "Name of the Vault."
  type        = string
}

variable "vault_type" {
  description = "Type of the Vault."
  type        = string
  default     = "DEFAULT"

  validation {
    condition = contains(
      ["DEFAULT", "VIRTUAL_PRIVATE"],
      var.vault_type
    )
    error_message = "vault_type must be DEFAULT or VIRTUAL_PRIVATE."
  }
}

variable "key_name" {
  description = "Name of the encryption key."
  type        = string
}

variable "secret_names" {
  description = "Names of secrets to create in the Vault."
  type        = set(string)
  default     = []
}

variable "freeform_tags" {
  description = "Freeform tags applied to Vault, key and secrets."
  type        = map(string)
  default     = {}
}
