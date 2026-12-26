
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


output "vault_meta" {
  description = "OCI Vault and KMS metadata by account"

  value = {
    delta = {
      vault_id            = module.delta_vault.vault_id
      key_id              = module.delta_vault.key_id
      crypto_endpoint     = module.delta_vault.crypto_endpoint
      management_endpoint = module.delta_vault.management_endpoint
    }

    zulu = {
      vault_id            = module.zulu_vault.vault_id
      key_id              = module.zulu_vault.key_id
      crypto_endpoint     = module.zulu_vault.crypto_endpoint
      management_endpoint = module.zulu_vault.management_endpoint
    }
  }
}


output "vault_secrets" {
  description = "Vault secret names mapped to their OCIDs by account"

  value = {
    delta = {
      for name, secret in module.delta_vault.secrets :
      name => secret.id
    }

    zulu = {
      for name, secret in module.zulu_vault.secrets :
      name => secret.id
    }
  }
}
