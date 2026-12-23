variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "vcn_id" {
  description = "OCID of the VCN"
  type        = string
}

variable "name" {
  description = "Display name of the NSG"
  type        = string
}

variable "ingress_rules" {
  description = "Ingress security rules"
  type = list(object({
    protocol    = string
    source      = string
    source_type = optional(string, "CIDR_BLOCK")
    description = optional(string)
    stateless   = optional(bool, false)

    tcp_options = optional(object({
      min = number
      max = number
    }))

    udp_options = optional(object({
      min = number
      max = number
    }))

    icmp_options = optional(object({
      type = number
      code = optional(number)
    }))
  }))
  default = []
}

variable "egress_rules" {
  description = "Egress security rules"
  type = list(object({
    protocol         = string
    destination      = string
    destination_type = optional(string, "CIDR_BLOCK")
    description      = optional(string)
    stateless        = optional(bool, false)

    tcp_options = optional(object({
      min = number
      max = number
    }))

    udp_options = optional(object({
      min = number
      max = number
    }))

    icmp_options = optional(object({
      type = number
      code = optional(number)
    }))
  }))
  default = []
}

variable "freeform_tags" {
  description = "Freeform tags assigned to the NSG"
  type        = map(string)
  default     = {}
}
