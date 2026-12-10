# resource "oci_identity_compartment" "selfhosting" {
#   provider = oci.delta
#   #Required
#   compartment_id = local.delta.tenancy_ocid
#   description    = "Self Hosting"
#   name           = "selfhosting"

#   #Optional
#   enable_delete = false
#   # freeform_tags = {"Department"= "Finance"}
# }

resource "oci_identity_compartment" "this" {
  compartment_id = var.tenancy_ocid
  name           = var.name
  description    = var.description
  enable_delete  = false
}
