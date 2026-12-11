variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "vcn_id" {
  description = "OCID of the VCN"
  type        = string
}

variable "name" {
  description = "Display name of the route table"
  type        = string
}

variable "route_rules" {
  description = "List of route rules"

  type = list(object({
    destination       = string
    destination_type  = optional(string, "CIDR_BLOCK")
    network_entity_id = string
    description       = optional(string)
  }))

  default = []
}

variable "freeform_tags" {
  description = "Freeform tags assigned to the route table"
  type        = map(string)
  default     = {}
}
