locals {
  zulu_vault_secrets = toset([
    "tailscale-auth-key",
    "ubuntu-authorized-key"
  ])
}

module "zulu_vault" {
  source = "./modules/oci_vault"

  providers = {
    oci = oci.zulu
  }

  compartment_id = module.zulu_compartment.id

  vault_name = "homelab-secrets"
  key_name   = "homelab-secrets-key"

  secret_names = local.zulu_vault_secrets

  freeform_tags = merge(
    local.common_tags,
    local.account_tags.zulu
  )
}
