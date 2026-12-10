output "subnet_id" {
  value = oci_core_subnet.this.id
}

output "vcn_id" {
  value = oci_core_vcn.this.id
}

# output "ssh_nsg_id" {
#   value = oci_core_network_security_group.ssh.id
# }
