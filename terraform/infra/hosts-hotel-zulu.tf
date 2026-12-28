locals {
  hotel_zulu_instances = {
    alpha = {
      display_name = "hotel-zulu-alpha"
      initial_ip   = "192.168.0.101"
      # initial_ip = "100.118.134.15"
      groups = [
        local.groups.hotel,
        local.groups.hotel_zulu,
        local.groups.k3s_cluster,
        local.groups.k3s_server,
        local.groups.k3s_traefik,
        local.groups.tailscale,
      ]
    }

    bravo = {
      display_name = "hotel-zulu-bravo"
      initial_ip   = "192.168.0.102"
      # initial_ip = "100.104.110.10"
      groups = [
        local.groups.hotel,
        local.groups.hotel_zulu,
        local.groups.k3s_agent,
        local.groups.k3s_cluster,
        local.groups.tailscale,
      ]
    }
  }
}
