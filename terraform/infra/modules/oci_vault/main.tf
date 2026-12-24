resource "oci_kms_vault" "this" {
  compartment_id = var.compartment_id
  display_name   = var.vault_name
  vault_type     = var.vault_type

  freeform_tags = var.freeform_tags
}

resource "oci_kms_key" "this" {
  compartment_id      = var.compartment_id
  display_name        = var.key_name
  management_endpoint = oci_kms_vault.this.management_endpoint
  protection_mode     = var.key_protection_mode

  key_shape {
    algorithm = "AES"
    length    = 32
  }

  freeform_tags = var.freeform_tags
}

resource "oci_vault_secret" "this" {
  for_each = var.secret_names

  compartment_id = var.compartment_id
  vault_id       = oci_kms_vault.this.id
  key_id         = oci_kms_key.this.id

  secret_name = each.value

  secret_content {
    content_type = "BASE64"
    content      = base64encode("WARNING_INIT_PLACEHOLDER")
  }

  lifecycle {
    ignore_changes = [
      secret_content
    ]
  }

  freeform_tags = var.freeform_tags
}
