locals {
  ansible_hosts = merge(
    {
      for name, instance in module.delta_instances :
      "oscar-delta-${name}" => {
        ansible_host                 = instance.public_ip
        ansible_ssh_private_key_file = "../keys/ubuntu_authorized_key"
        ansible_user                 = "ubuntu"
        oci_account                  = "delta"

        ansible_groups = local.instances.oci.delta[name].tags.ansible_groups
      }
    },
    {
      for name, instance in module.zulu_instances :
      "oscar-zulu-${name}" => {
        ansible_host                 = instance.public_ip
        ansible_ssh_private_key_file = "../keys/ubuntu_authorized_key"
        ansible_user                 = "ubuntu"
        oci_account                  = "zulu"

        ansible_groups = local.instances.oci.zulu[name].tags.ansible_groups
      }
    }
  )

  ansible_groups = sort(distinct(flatten([
    for host in values(local.ansible_hosts) : host.ansible_groups
  ])))

  ansible_inventory = merge(
    {
      _meta = {
        hostvars = {
          for name, host in local.ansible_hosts :
          name => {
            ansible_host = host.ansible_host
            ansible_user = host.ansible_user
            oci_account  = host.oci_account
          }
        }
      }

      all = {
        children = concat(local.ansible_groups, ["ungrouped"])
      }

      ungrouped = {
        hosts = [
          for name, host in local.ansible_hosts :
          name if length(host.ansible_groups) == 0
        ]
      }
    },
    {
      for group in local.ansible_groups :
      group => {
        hosts = [
          for name, host in local.ansible_hosts :
          name if contains(host.ansible_groups, group)
        ]
      }
    }
  )
}
