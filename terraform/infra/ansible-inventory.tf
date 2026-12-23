locals {
  inventory_instances = {
    zulu = {
      for name, instance in module.zulu_compute :
      name => {
        display_name = instance.display_name
        ansible_host = instance.public_ip
        groups       = instance.groups
      }
    }

    delta = {
      for name, instance in module.delta_compute :
      name => {
        display_name = instance.display_name
        ansible_host = instance.public_ip
        groups       = instance.groups
      }
    }

    hotel = {
      for name, instance in local.hotel_zulu_instances :
      name => {
        display_name = instance.display_name
        ansible_host = instance.initial_ip
        groups       = instance.groups
      }
    }
  }

  inventory_hosts = flatten([
    for zone, instances in local.inventory_instances : [
      for instance in values(instances) : {
        name         = instance.display_name
        ansible_host = instance.ansible_host
        groups       = instance.groups
      }
    ]
  ])

  inventory_group_names = toset(flatten([
    for instance in local.inventory_hosts : instance.groups
  ]))

  inventory_groups = {
    for group in local.inventory_group_names :
    group => {
      hosts = {
        for instance in local.inventory_hosts :
        instance.name => {
          ansible_host = instance.ansible_host
        }
        if contains(instance.groups, group)
      }
    }
  }
}

resource "local_file" "public_inventory" {
  filename = "${path.module}/../../ansible/inventory/public.yaml"

  content = yamlencode({
    all = {
      vars = {
        ansible_user = "ubuntu"
      }

      children = local.inventory_groups
    }
  })

  file_permission      = "0644"
  directory_permission = "0755"
}
