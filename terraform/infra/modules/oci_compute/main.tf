
locals {
  display_name = "oscar-${var.account}-${var.instance_name}"
}

resource "oci_core_instance" "this" {
  availability_domain = var.availability_domain
  compartment_id      = var.compartment_id
  display_name        = local.display_name
  shape               = var.shape

  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = var.assign_public_ip
    assign_ipv6ip    = var.assign_ipv6ip
    nsg_ids          = var.nsg_ids
  }

  dynamic "shape_config" {
    for_each = var.shape_config == null ? [] : [var.shape_config]

    content {
      ocpus         = shape_config.value.ocpus
      memory_in_gbs = shape_config.value.memory_in_gbs
    }
  }

  source_details {
    source_type             = "image"
    source_id               = var.image_id
    boot_volume_size_in_gbs = var.boot_volume_size_in_gbs
  }

  metadata      = var.metadata
  freeform_tags = var.freeform_tags

  lifecycle {
    precondition {
      condition = (
        var.shape != "VM.Standard.A1.Flex" ||
        var.shape_config != null
      )
      error_message = "VM.Standard.A1.Flex requires shape_config."
    }

    precondition {
      condition = (
        var.shape == "VM.Standard.A1.Flex" ||
        var.shape_config == null
      )
      error_message = "shape_config should only be specified for VM.Standard.A1.Flex."
    }
  }
}

data "oci_core_vnic_attachments" "this" {
  compartment_id = var.compartment_id
  instance_id    = oci_core_instance.this.id
}

data "oci_core_vnic" "this" {
  vnic_id = data.oci_core_vnic_attachments.this.vnic_attachments[0].vnic_id
}
