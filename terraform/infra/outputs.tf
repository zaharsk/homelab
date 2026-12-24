output "instances" {
  description = "Compute instances and hosts"

  value = {
    zulu = {
      for name, instance in module.zulu_compute :
      name => {
        display_name   = instance.display_name
        public_ip      = instance.public_ip
        private_ip     = instance.private_ip
        ipv6_address   = instance.ipv6_address
        ipv6_addresses = instance.ipv6_addresses
        shape          = instance.shape
        state          = instance.state
        groups         = instance.groups
      }
    }

    delta = {
      for name, instance in module.delta_compute :
      name => {
        display_name   = instance.display_name
        public_ip      = instance.public_ip
        private_ip     = instance.private_ip
        ipv6_address   = instance.ipv6_address
        ipv6_addresses = instance.ipv6_addresses
        shape          = instance.shape
        state          = instance.state
        groups         = instance.groups
      }
    }


    hotel = {
      for name, instance in local.hotel_zulu_instances :
      name => {
        display_name   = instance.display_name
        public_ip      = instance.initial_ip
        private_ip     = instance.initial_ip
        ipv6_address   = null
        ipv6_addresses = []
        shape          = null
        state          = null
        groups         = instance.groups
      }
    }

  }
}

output "vault_secrets" {
  description = "Secret names mapped to their OCIDs by account"

  value = {
    zulu = {
      for name, secret in module.zulu_vault.secrets :
      name => secret.id
    }

    # delta = {
    #   for name, secret in module.delta_vault.secrets :
    #   name => secret.id
    # }
  }
}
