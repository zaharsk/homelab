# locals {
#   protocols = {
#     "1"  = "icmp"
#     "6"  = "tcp"
#     "17" = "udp"
#     "58" = "icmp_v6"
#   }
# }

locals {
  nsg = {
    SSH = {
      description = "SSH access"
      ingress = [
        {
          protocol = "6"
          source   = "0.0.0.0/0"
          port     = 2528
        }
      ]
    }

    HTTP = {
      description = "HTTPS access"

      ingress = [
        {
          protocol = "6"
          source   = "0.0.0.0/0"
          port     = 80
        }
      ]
    }

    HTTPS = {
      description = "HTTPS access"

      ingress = [
        {
          protocol = "6"
          source   = "0.0.0.0/0"
          port     = 443
        }
      ]
    }
  }
}
