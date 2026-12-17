### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Compartment
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_compartment_id" {
  description = "Compartment OCID in DELTA account"
  value       = module.delta_compartment.id
}

output "zulu_compartment_id" {
  description = "Compartment OCID in ZULU account"
  value       = module.zulu_compartment.id
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### VCN
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_vcn_id" {
  description = "VCN OCID in DELTA account"
  value       = module.delta_vcn.id
}

output "zulu_vcn_id" {
  description = "VCN OCID in ZULU account"
  value       = module.zulu_vcn.id
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Internet Gateway (IGW)
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_internet_gateway_id" {
  description = "Internet Gateway OCID in DELTA account"
  value       = module.delta_internet_gateway.id
}

output "zulu_internet_gateway_id" {
  description = "Internet Gateway OCID in ZULU account"
  value       = module.zulu_internet_gateway.id
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Route Table
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_route_table_id" {
  description = "Public route table OCID in DELTA"
  value       = module.delta_route_table.id
}

output "zulu_route_table_id" {
  description = "Public route table OCID in ZULU"
  value       = module.zulu_route_table.id
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Subnet
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_subnet_id" {
  description = "Public subnet OCID in DELTA"
  value       = module.delta_subnet.id
}

output "zulu_subnet_id" {
  description = "Public subnet OCID in ZULU"
  value       = module.zulu_subnet.id
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### Network Security Groups (NSG)
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_nsg_ids" {
  description = "Map of NSG names to OCIDs in DELTA"

  value = {
    for name, nsg in module.delta_nsg :
    name => nsg.id
  }
}

output "zulu_nsg_ids" {
  description = "Map of NSG names to OCIDs in ZULU"

  value = {
    for name, nsg in module.zulu_nsg :
    name => nsg.id
  }
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### OCI Compute
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_compute_instances" {
  description = "Compute instances in the DELTA account"

  value = {
    for name, instance in module.delta_compute : name => {
      id           = instance.id
      display_name = instance.display_name
      shape        = instance.shape
      state        = instance.state
      public_ip    = instance.public_ip
      private_ip   = instance.private_ip
      groups       = instance.groups
    }
  }
}

output "zulu_compute_instances" {
  description = "Compute instances in the ZULU account"

  value = {
    for name, instance in module.zulu_compute : name => {
      id           = instance.id
      display_name = instance.display_name
      shape        = instance.shape
      state        = instance.state
      public_ip    = instance.public_ip
      private_ip   = instance.private_ip
      groups       = instance.groups
    }
  }
}

### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### OCI Vault
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "delta_vault" {
  description = "DELTA Vault information."

  value = {
    vault_id            = module.delta_vault.vault_id
    vault_name          = module.delta_vault.vault_name
    vault_state         = module.delta_vault.vault_state
    key_id              = module.delta_vault.key_id
    key_name            = module.delta_vault.key_name
    key_state           = module.delta_vault.key_state
    management_endpoint = module.delta_vault.management_endpoint
    crypto_endpoint     = module.delta_vault.crypto_endpoint
    secrets             = module.delta_vault.secrets
  }
}

output "zulu_vault" {
  description = "ZULU Vault information."

  value = {
    vault_id            = module.zulu_vault.vault_id
    vault_name          = module.zulu_vault.vault_name
    vault_state         = module.zulu_vault.vault_state
    key_id              = module.zulu_vault.key_id
    key_name            = module.zulu_vault.key_name
    key_state           = module.zulu_vault.key_state
    management_endpoint = module.zulu_vault.management_endpoint
    crypto_endpoint     = module.zulu_vault.crypto_endpoint
    secrets             = module.zulu_vault.secrets
  }
}


### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###
### HashiCorp Vault Auto Unseal
### === ### === ### === ### === ### === ### === ### === ### === ### === ### === ###

output "vault_autounseal_config" {
  description = "OCI KMS configuration for HashiCorp Vault."

  value = {
    key_id              = module.delta_vault.key_id
    crypto_endpoint     = module.delta_vault.crypto_endpoint
    management_endpoint = module.delta_vault.management_endpoint
  }
}
