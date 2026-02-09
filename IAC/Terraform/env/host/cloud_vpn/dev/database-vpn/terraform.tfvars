project_id = "rahul-management"
region     = "us-east4"

vpn_ha = {
  "dev-01-us-east4-cloud-vpn" = {
    project_id = "rahul-management"
    region     = "us-east4"
    vpc_name   = "dev-main-vpc"
    router_asn = 65000

    peer_external_gateway = {
      redundancy_type = "FOUR_IPS_REDUNDANCY"
      interfaces = [{
        id         = 0
        ip_address = "23.22.204.77"
        },
        {
          id         = 1
          ip_address = "54.146.242.209"
        },
        {
          id         = 2
          ip_address = "52.207.16.183"
        },
        {
          id         = 3
          ip_address = "52.207.189.210"
      }]
    }

    tunnels = {
      dev-01-us-east4-vpn-tunnel-0 = {
        bgp_peer = {
          address = "169.254.117.157" # add bgp_peer address here
          asn     = 65002
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.1.124.0/22" = "dev-redis-01-psa"
            "10.1.120.0/22" = "dev-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.117.158/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 0
        peer_external_gateway_interface = 0
        shared_secret                   = "" #secret_key_phrase2
      }
      dev-01-us-east4-vpn-tunnel-1 = {
        bgp_peer = {
          address = "169.254.190.109" # add bgp_peer address here
          asn     = 65002
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.1.124.0/22" = "dev-redis-01-psa"
            "10.1.120.0/22" = "dev-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.190.110/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 0
        peer_external_gateway_interface = 1
        shared_secret                   = "" #secret_key_phrase3
      }
      dev-01-us-east4-vpn-tunnel-2 = {
        bgp_peer = {
          address = "169.254.190.169" # add bgp_peer address here
          asn     = 65002
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.1.124.0/22" = "dev-redis-01-psa"
            "10.1.120.0/22" = "dev-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.190.170/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 1
        peer_external_gateway_interface = 2
        shared_secret                   = "" #secret_key_phrase0

      }
      dev-01-us-east4-vpn-tunnel-3 = {
        bgp_peer = {
          address = "169.254.135.117" # add bgp_peer address here
          asn     = 65002
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.1.124.0/22" = "dev-redis-01-psa"
            "10.1.120.0/22" = "dev-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.135.118/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 1
        peer_external_gateway_interface = 3
        shared_secret                   = "" #secret_key_phrase1
      }
    }
  },
}
