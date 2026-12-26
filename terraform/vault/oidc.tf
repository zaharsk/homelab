resource "vault_identity_oidc_scope" "profile" {
  name = "profile"

  template = <<EOT
  {
    "name": {{identity.entity.metadata.display_name}},
    "display_name": {{identity.entity.metadata.display_name}},
    "login": {{identity.entity.metadata.username}},
    "username": {{identity.entity.metadata.username}},
    "nickname": {{identity.entity.metadata.username}}
  }
  EOT
}
# Standart claims for profile= https=//openid.net/specs/openid-connect-core-1_0.html#StandardClaims

resource "vault_identity_oidc_scope" "email" {
  name     = "email"
  template = <<EOT
{
  "email"          : {{identity.entity.metadata.email}},
  "email_verified" : true
}
EOT
}

resource "vault_identity_oidc_scope" "groups" {
  name     = "groups"
  template = <<EOT
{
  "groups" : {{identity.entity.groups.names}}
}
EOT
}


resource "vault_identity_oidc_key" "main" {
  allowed_client_ids = ["*"]
  name               = "main"
}

###############################################################################
### Arcane
###############################################################################
resource "vault_identity_oidc_assignment" "arcane" {
  name = "arcane-assignment"
  group_ids = [
    vault_identity_group.list["arcane_admins"].id
  ]
}

resource "vault_identity_oidc_client" "arcane" {
  name = "arcane"
  key  = vault_identity_oidc_key.main.name
  assignments = [
    vault_identity_oidc_assignment.arcane.name
  ]

  redirect_uris = [
    "https://arcane.unco.games/auth/oidc/callback"
  ]
}

output "oidc_arcane" {
  value = {
    client_id     = vault_identity_oidc_client.arcane.client_id
    client_secret = vault_identity_oidc_client.arcane.client_secret
  }
  sensitive = true
}

###############################################################################
### ArgoCD
###############################################################################
resource "vault_identity_oidc_assignment" "argocd" {
  name = "argocd-assignment"
  group_ids = [
    vault_identity_group.list["argocd-admins"].id
  ]
}

resource "vault_identity_oidc_client" "argocd" {
  name = "argocd"
  key  = vault_identity_oidc_key.main.name
  assignments = [
    vault_identity_oidc_assignment.argocd.name
  ]

  redirect_uris = [
    "https://argocd.unco.games/auth/callback"
  ]
}

output "oidc_argocd" {
  value = {
    client_id     = vault_identity_oidc_client.argocd.client_id
    client_secret = vault_identity_oidc_client.argocd.client_secret
  }
  sensitive = true
}

###############################################################################
### Forgejo
###############################################################################
resource "vault_identity_oidc_assignment" "forgejo" {
  name = "forgejo-assignment"
  group_ids = [
    vault_identity_group.list["forgejo_admins"].id
  ]
}

resource "vault_identity_oidc_client" "forgejo" {
  name = "forgejo"
  key  = vault_identity_oidc_key.main.name
  assignments = [
    vault_identity_oidc_assignment.forgejo.name
  ]

  redirect_uris = [
    "https://forgejo.unco.games/user/oauth2/vault/callback"
  ]
}

output "oidc_forgejo" {
  value = {
    client_id     = vault_identity_oidc_client.forgejo.client_id
    client_secret = vault_identity_oidc_client.forgejo.client_secret
  }
  sensitive = true
}

###############################################################################
### Technitium
###############################################################################
resource "vault_identity_oidc_assignment" "technitium" {
  name = "technitium-assignment"
  group_ids = [
    vault_identity_group.list["technitium_admins"].id
  ]
}

resource "vault_identity_oidc_client" "technitium" {
  name = "technitium"
  key  = vault_identity_oidc_key.main.name
  assignments = [
    vault_identity_oidc_assignment.technitium.name
  ]

  redirect_uris = [
    "https://technitium.unco.games/sso/callback"
  ]
}

output "oidc_technitium" {
  value = {
    client_id     = vault_identity_oidc_client.technitium.client_id
    client_secret = vault_identity_oidc_client.technitium.client_secret
  }
  sensitive = true
}

###############################################################################
### 
###############################################################################

resource "vault_identity_oidc_provider" "default" {
  name          = "default"
  https_enabled = true

  allowed_client_ids = [
    "*",
    # vault_identity_oidc_client.arcane.client_id,
    # vault_identity_oidc_client.argocd.client_id,
    # vault_identity_oidc_client.forgejo.client_id,
    # vault_identity_oidc_client.technitium.client_id,
  ]

  scopes_supported = [
    vault_identity_oidc_scope.profile.name,
    vault_identity_oidc_scope.email.name,
    vault_identity_oidc_scope.groups.name
  ]
}

output "oidc_provider" {
  value = {
    issuer = vault_identity_oidc_provider.default.issuer
    info   = "${vault_identity_oidc_provider.default.issuer}/.well-known/openid-configuration"
  }
}
