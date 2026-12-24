locals {
  hotel_zulu_instances = {
    alpha = {
      display_name = "hotel-zulu-alpha"
      initial_ip   = "192.168.0.101"
      groups = [
        local.groups.k3s_agent,
        local.groups.k3s_cluster,
        local.groups.tailscale,
      ]
    }

    bravo = {
      display_name = "hotel-zulu-bravo"
      initial_ip   = "192.168.0.102"
      groups = [
        local.groups.k3s_agent,
        local.groups.k3s_cluster,
        local.groups.tailscale,
      ]
    }
  }
}
