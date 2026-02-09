project_id = "rahul-management"
region     = "europe-west3"

vpn_ha = {
  "prod-eu-01-eu-west3-cloud-vpn" = {
    project_id = "rahul-management"
    region     = "europe-west3"
    vpc_name   = "prod-eu-main-vpc"
    router_asn = 65000

    peer_external_gateway = {
      redundancy_type = "FOUR_IPS_REDUNDANCY"
      interfaces = [{
        id         = 0
        ip_address = "18.193.52.26"
        },
        {
          id         = 1
          ip_address = "52.59.161.108"
        },
        {
          id         = 2
          ip_address = "3.73.227.224"
        },
        {
          id         = 3
          ip_address = "18.157.135.42"
      }]
    }

    tunnels = {
      prod-eu-01-eu-west3-vpn-tunnel-0 = {
        bgp_peer = {
          address = "169.254.67.1" # add bgp_peer address here
          asn     = 65001
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.3.124.0/22" = "prod-eu-redis-01-psa"
            "10.3.120.0/22" = "prod-eu-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.67.2/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 0
        peer_external_gateway_interface = 0
        shared_secret                   = "" #secret_key_phrase2
      }
      prod-eu-01-eu-west3-vpn-tunnel-1 = {
        bgp_peer = {
          address = "169.254.10.177" # add bgp_peer address here
          asn     = 65001
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.3.124.0/22" = "prod-eu-redis-01-psa"
            "10.3.120.0/22" = "prod-eu-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.10.178/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 0
        peer_external_gateway_interface = 1
        shared_secret                   = "" #secret_key_phrase3
      }
      prod-eu-01-eu-west3-vpn-tunnel-2 = {
        bgp_peer = {
          address = "169.254.248.209" # add bgp_peer address here
          asn     = 65001
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.3.124.0/22" = "prod-eu-redis-01-psa"
            "10.3.120.0/22" = "prod-eu-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.248.210/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 1
        peer_external_gateway_interface = 2
        shared_secret                   = "" #secret_key_phrase0

      }
      prod-eu-01-eu-west3-vpn-tunnel-3 = {
        bgp_peer = {
          address = "169.254.144.113" # add bgp_peer address here
          asn     = 65001
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.3.124.0/22" = "prod-eu-redis-01-psa"
            "10.3.120.0/22" = "prod-eu-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.144.114/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 1
        peer_external_gateway_interface = 3
        shared_secret                   = "" #secret_key_phrase1
      }
    }
  },
}
