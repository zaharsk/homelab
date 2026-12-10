variable "compartment_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "nsg_ids" {
  type    = list(string)
  default = []
}

variable "availability_domain" {
  type = string
}

variable "display_name" {
  type = string
}

variable "shape" {
  type = string
}

variable "ocpus" {
  type    = number
  default = 2
}

variable "memory_in_gbs" {
  type    = number
  default = 8
}

variable "boot_volume_size_in_gbs" {
  description = "Boot volume size in GB"
  type        = number
  default     = 50

  validation {
    condition     = var.boot_volume_size_in_gbs >= 50
    error_message = "Boot volume size must be at least 50 GB."
  }
}

variable "image_id" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "freeform_tags" {
  description = "OCI Freeform Tags"
  type        = map(string)
  default     = {}
}
