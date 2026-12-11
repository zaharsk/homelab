variable "parent_compartment_id" {
  description = "OCID of the parent compartment"
  type        = string
}

variable "name" {
  description = "Name of the compartment"
  type        = string
}

variable "description" {
  description = "Description of the compartment"
  type        = string
  default     = null
}

variable "enable_delete" {
  description = "Whether the compartment can be deleted"
  type        = bool
  default     = false
}

variable "freeform_tags" {
  description = "Freeform tags assigned to the compartment"
  type        = map(string)
  default     = {}
}
