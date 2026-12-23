
output "id" {
  description = "OCID of the Compute Instance"
  value       = oci_core_instance.this.id
}

output "display_name" {
  description = "Display name of the Compute Instance"
  value       = oci_core_instance.this.display_name
}

output "availability_domain" {
  description = "Availability Domain"
  value       = oci_core_instance.this.availability_domain
}

output "shape" {
  description = "Compute shape"
  value       = oci_core_instance.this.shape
}

output "state" {
  description = "Instance lifecycle state"
  value       = oci_core_instance.this.state
}

output "boot_volume_size_in_gbs" {
  description = "Configured boot volume size in GB"
  value       = var.boot_volume_size_in_gbs
}

output "groups" {
  description = "Ansible inventory groups"
  value       = var.groups
}

output "public_ip" {
  description = "Public IPv4 address of the instance"
  value       = oci_core_instance.this.public_ip
}

output "private_ip" {
  description = "Private IPv4 address of the instance"
  value       = oci_core_instance.this.private_ip
}

output "ipv6_address" {
  description = "First IPv6 address assigned to the primary VNIC"
  value       = try(data.oci_core_vnic.this.ipv6addresses[0], null)
}

output "ipv6_addresses" {
  description = "All IPv6 addresses assigned to the primary VNIC"
  value       = data.oci_core_vnic.this.ipv6addresses
}
