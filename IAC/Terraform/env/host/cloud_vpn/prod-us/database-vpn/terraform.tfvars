project_id = "rahul-management"
region     = "us-east4"

vpn_ha = {
  "prod-us-01-us-east4-cloud-vpn" = {
    project_id = "rahul-management"
    region     = "us-east4"
    vpc_name   = "prod-us-main-vpc"
    router_asn = 65000

    peer_external_gateway = {
      redundancy_type = "FOUR_IPS_REDUNDANCY"
      interfaces = [{
        id         = 0
        ip_address = "13.217.177.33"
        },
        {
          id         = 1
          ip_address = "18.208.70.51"
        },
        {
          id         = 2
          ip_address = "34.195.194.73"
        },
        {
          id         = 3
          ip_address = "52.70.237.57"
      }]
    }

    tunnels = {
      prod-us-01-us-east4-vpn-tunnel-0 = {
        bgp_peer = {
          address = "169.254.87.237" # add bgp_peer address here
          asn     = 64512
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.2.124.0/22" = "prod-us-redis-01-psa"
            "10.2.120.0/22" = "prod-us-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.87.238/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 0
        peer_external_gateway_interface = 0
        shared_secret                   = "" #secret_key_phrase2
      }
      prod-us-01-us-east4-vpn-tunnel-1 = {
        bgp_peer = {
          address = "169.254.224.217" # add bgp_peer address here
          asn     = 64512
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.2.124.0/22" = "prod-us-redis-01-psa"
            "10.2.120.0/22" = "prod-us-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.224.218/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 0
        peer_external_gateway_interface = 1
        shared_secret                   = "" #secret_key_phrase3
      }
      prod-us-01-us-east4-vpn-tunnel-2 = {
        bgp_peer = {
          address = "169.254.169.129" # add bgp_peer address here
          asn     = 64512
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.2.124.0/22" = "prod-us-redis-01-psa"
            "10.2.120.0/22" = "prod-us-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.169.130/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 1
        peer_external_gateway_interface = 2
        shared_secret                   = "" #secret_key_phrase0

      }
      prod-us-01-us-east4-vpn-tunnel-3 = {
        bgp_peer = {
          address = "169.254.68.253" # add bgp_peer address here
          asn     = 64512
        }
        bgp_peer_options = {
          advertise_ip_ranges = {
            "10.2.124.0/22" = "prod-us-redis-01-psa"
            "10.2.120.0/22" = "prod-us-sql-01-psa"
          }
          advertise_mode   = "CUSTOM"
          advertise_groups = ["ALL_SUBNETS"]
        }
        bgp_session_range               = "169.254.68.254/30" # add bgp_session_range here
        ike_version                     = 2
        vpn_gateway_interface           = 1
        peer_external_gateway_interface = 3
        shared_secret                   = "" #secret_key_phrase1
      }
    }
  },
}
