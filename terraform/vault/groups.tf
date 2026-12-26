locals {
  groups = {
    "admins" : {
      "policies" : [
        "admin"
      ],
      "members" : [
        "zakhar"
      ]
    },
    "arcane_admins" : {
      "policies" : [],
      "members" : [
        "zakhar"
      ]
    },
    "argocd-admins" : {
      "policies" : [],
      "members" : [
        "zakhar"
      ]
    },
    "argocd-developers" : {
      "policies" : [],
      "members" : [

      ]
    },
    "argocd-readers" : {
      "policies" : [],
      "members" : [

      ]
    },
    "forgejo_admins" : {
      "policies" : [],
      "members" : [
        "zakhar"
      ]
    },
    "forgejo_users" : {
      "policies" : [],
      "members" : [
        "zakhar"
      ]
    },
    "technitium_admins" : {
      "policies" : [],
      "members" : [
        "zakhar"
      ]
    },
  }
}

resource "vault_identity_group" "list" {
  for_each = local.groups
  name     = each.key
  policies = each.value.policies
  member_entity_ids = [
    for username in each.value.members :
    vault_identity_entity.users[username].id
  ]
}
