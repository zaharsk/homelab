variable "compartment_id" {
  description = "OCID of the compartment where the VCN will be created"
  type        = string
}

variable "name" {
  description = "VCN display name"
  type        = string
}

variable "cidr_block" {
  description = "IPv4 CIDR block assigned to the VCN"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.cidr_block))
    error_message = "The cidr_block must be a valid IPv4 CIDR block."
  }
}

variable "dns_label" {
  description = "DNS label for the VCN"
  type        = string
  default     = null

  validation {
    condition = (
      var.dns_label == null ||
      can(regex("^[a-z][a-z0-9]{0,14}$", var.dns_label))
    )
    error_message = "The DNS label must start with a lowercase letter and contain only lowercase letters and numbers, with a maximum length of 15 characters."
  }
}

variable "is_ipv6enabled" {
  description = "Enable Oracle-assigned IPv6 GUA prefix for the VCN"
  type        = bool
  default     = false
}

variable "freeform_tags" {
  description = "Freeform tags assigned to the VCN"
  type        = map(string)
  default     = {}
}
