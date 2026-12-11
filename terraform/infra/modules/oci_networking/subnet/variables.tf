variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "vcn_id" {
  description = "OCID of the VCN"
  type        = string
}

variable "name" {
  description = "Display name of the subnet"
  type        = string
}

variable "vcn_cidr_block" {
  description = "CIDR block of the parent VCN"
  type        = string
}

variable "route_table_id" {
  description = "OCID of the route table assigned to the subnet"
  type        = string
}

variable "dns_label" {
  description = "DNS label of the subnet"
  type        = string
}

variable "prohibit_public_ip_on_vnic" {
  description = "Whether VNICs in this subnet are prohibited from having public IP addresses"
  type        = bool
  default     = false
}

variable "freeform_tags" {
  description = "Freeform tags assigned to the subnet"
  type        = map(string)
  default     = {}
}
