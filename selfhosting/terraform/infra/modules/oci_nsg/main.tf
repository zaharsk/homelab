resource "oci_core_network_security_group" "this" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = var.display_name
}

resource "oci_core_network_security_group_security_rule" "ingress" {
  for_each = {
    for index, rule in var.ingress : tostring(index) => rule
  }

  network_security_group_id = oci_core_network_security_group.this.id

  direction   = "INGRESS"
  protocol    = each.value.protocol
  source      = each.value.source
  source_type = "CIDR_BLOCK"

  dynamic "tcp_options" {
    for_each = each.value.protocol == "6" ? [each.value.port] : []

    content {
      destination_port_range {
        min = tcp_options.value
        max = tcp_options.value
      }
    }
  }

  dynamic "udp_options" {
    for_each = each.value.protocol == "17" ? [each.value.port] : []

    content {
      destination_port_range {
        min = udp_options.value
        max = udp_options.value
      }
    }
  }
}
