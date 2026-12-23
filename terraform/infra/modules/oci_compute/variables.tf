
variable "account" {
  description = "OCI account name"
  type        = string

  validation {
    condition     = contains(["delta", "zulu"], var.account)
    error_message = "Account must be delta or zulu."
  }
}

variable "instance_name" {
  description = "Instance name suffix, e.g. alpha, bravo"
  type        = string
}

variable "compartment_id" {
  description = "OCID of the compartment"
  type        = string
}

variable "availability_domain" {
  description = "Availability Domain for the instance"
  type        = string
}

variable "shape" {
  description = "OCI Compute shape"
  type        = string
}

variable "image_id" {
  description = "OCID of the boot image"
  type        = string
}

variable "boot_volume_size_in_gbs" {
  description = "Boot volume size in GB"
  type        = number

  validation {
    condition = (
      var.boot_volume_size_in_gbs >= 50 &&
      var.boot_volume_size_in_gbs <= 32768
    )
    error_message = "Boot volume size must be between 50 and 32768 GB."
  }
}

variable "subnet_id" {
  description = "OCID of the subnet"
  type        = string
}

variable "nsg_ids" {
  description = "List of Network Security Group OCIDs"
  type        = list(string)
  default     = []
}

variable "groups" {
  description = "Ansible inventory groups"
  type        = list(string)
  default     = []
}

variable "assign_public_ip" {
  description = "Whether to assign a public IPv4 address"
  type        = bool
  default     = true
}

variable "assign_ipv6ip" {
  description = "Whether to automatically assign an IPv6 address"
  type        = bool
  default     = false
}

variable "shape_config" {
  description = "Flexible shape configuration"
  type = object({
    ocpus         = number
    memory_in_gbs = number
  })
  default = null
}

variable "metadata" {
  description = "Instance metadata"
  type        = map(string)
  default     = {}
}

variable "freeform_tags" {
  description = "Freeform tags"
  type        = map(string)
  default     = {}
}
