resource "oci_core_network_security_group" "this" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = var.name

  freeform_tags = var.freeform_tags
}

resource "oci_core_network_security_group_security_rule" "ingress" {
  for_each = {
    for rule in var.ingress_rules :
    sha1(jsonencode(rule)) => rule
  }

  network_security_group_id = oci_core_network_security_group.this.id

  direction   = "INGRESS"
  protocol    = each.value.protocol
  source      = each.value.source
  source_type = each.value.source_type
  description = each.value.description
  stateless   = each.value.stateless

  dynamic "tcp_options" {
    for_each = each.value.tcp_options == null ? [] : [each.value.tcp_options]

    content {
      destination_port_range {
        min = tcp_options.value.min
        max = tcp_options.value.max
      }
    }
  }

  dynamic "udp_options" {
    for_each = each.value.udp_options == null ? [] : [each.value.udp_options]

    content {
      destination_port_range {
        min = udp_options.value.min
        max = udp_options.value.max
      }
    }
  }

  dynamic "icmp_options" {
    for_each = each.value.icmp_options == null ? [] : [each.value.icmp_options]

    content {
      type = icmp_options.value.type
      code = icmp_options.value.code
    }
  }
}

resource "oci_core_network_security_group_security_rule" "egress" {
  for_each = {
    for rule in var.egress_rules :
    sha1(jsonencode(rule)) => rule
  }

  network_security_group_id = oci_core_network_security_group.this.id

  direction        = "EGRESS"
  protocol         = each.value.protocol
  destination      = each.value.destination
  destination_type = each.value.destination_type
  description      = each.value.description
  stateless        = each.value.stateless

  dynamic "tcp_options" {
    for_each = each.value.tcp_options == null ? [] : [each.value.tcp_options]

    content {
      destination_port_range {
        min = tcp_options.value.min
        max = tcp_options.value.max
      }
    }
  }

  dynamic "udp_options" {
    for_each = each.value.udp_options == null ? [] : [each.value.udp_options]

    content {
      destination_port_range {
        min = udp_options.value.min
        max = udp_options.value.max
      }
    }
  }

  dynamic "icmp_options" {
    for_each = each.value.icmp_options == null ? [] : [each.value.icmp_options]

    content {
      type = icmp_options.value.type
      code = icmp_options.value.code
    }
  }
}
