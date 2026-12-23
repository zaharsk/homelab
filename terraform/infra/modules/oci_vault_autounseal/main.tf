resource "oci_identity_dynamic_group" "this" {
  compartment_id = var.tenancy_ocid

  name        = "${var.name}-instances"
  description = "Compute instances running HashiCorp Vault"

  matching_rule = "instance.id = '${var.instance_ocid}'"

  freeform_tags = var.freeform_tags
}

resource "oci_identity_policy" "this" {
  compartment_id = var.tenancy_ocid

  name        = "${var.name}-kms-access"
  description = "Allow HashiCorp Vault to use its OCI KMS encryption key"

  statements = [
    "Allow dynamic-group ${oci_identity_dynamic_group.this.name} to use keys in compartment id ${var.key_compartment_id} where target.key.id = '${var.key_id}'"
  ]

  freeform_tags = var.freeform_tags
}
