# output "delta_private_ips" {
#   value = {
#     for name, instance in module.delta_instances :
#     name => instance.private_ip
#   }
# }

# output "zulu_private_ips" {
#   value = {
#     for name, instance in module.zulu_instances :
#     name => instance.private_ip
#   }
# }

output "oscar-delta" {
  value = {
    for name, instance in module.delta_instances :
    name => instance.public_ip
  }
}

output "oscar-zulu" {
  value = {
    for name, instance in module.zulu_instances :
    name => instance.public_ip
  }
}

output "ansible_inventory" {
  description = "Dynamic Ansible inventory"
  value       = local.ansible_hosts
}
