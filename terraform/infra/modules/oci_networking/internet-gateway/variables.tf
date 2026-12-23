variable "compartment_id" {
  description = "OCID of the compartment where the Internet Gateway will be created"
  type        = string
}

variable "vcn_id" {
  description = "OCID of the VCN associated with the Internet Gateway"
  type        = string
}

variable "name" {
  description = "Display name of the Internet Gateway"
  type        = string
}

variable "enabled" {
  description = "Whether the Internet Gateway is enabled"
  type        = bool
  default     = true
}

variable "freeform_tags" {
  description = "Freeform tags assigned to the Internet Gateway"
  type        = map(string)
  default     = {}
}
