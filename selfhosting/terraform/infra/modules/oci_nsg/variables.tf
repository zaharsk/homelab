variable "compartment_id" {
  type = string
}

variable "vcn_id" {
  type = string
}

variable "description" {
  description = "Description of the NSG"
  type        = string
}

variable "display_name" {
  type = string
}

variable "ingress" {
  type = list(object({
    protocol = string
    source   = string
    port     = number
  }))
  default = []
}
