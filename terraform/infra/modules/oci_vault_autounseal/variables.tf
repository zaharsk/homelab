variable "tenancy_ocid" {
  description = "OCID of the OCI tenancy."
  type        = string
}

variable "instance_ocid" {
  description = "OCID of the Compute Instance running HashiCorp Vault."
  type        = string
}

variable "key_compartment_id" {
  description = "OCID of the compartment containing the OCI KMS key."
  type        = string
}

variable "key_id" {
  description = "OCID of the existing OCI KMS Master Encryption Key."
  type        = string
}

variable "name" {
  description = "Name prefix for IAM resources."
  type        = string
}

variable "freeform_tags" {
  description = "Freeform tags applied to IAM resources."
  type        = map(string)
  default     = {}
}
