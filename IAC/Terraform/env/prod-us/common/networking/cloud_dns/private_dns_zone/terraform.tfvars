/******************************************
  Private DNS Zone Details
*****************************************/


dns_private_zones = {

  dns_private_zone_01 = {
    name                               = "dev-hcm-hub-web-internal-private-zone"
    description                        = "This zone is used for private records of Internal Load Balancers."
    domain                             = "rahuldev.co."
    private_visibility_config_networks = ["projects/rahul-management/global/networks/dev-main-vpc"]
    labels = {
      organization = "rahul",
      createdby    = "terraform",
      zone         = "private"
    }
    recordsets = [
      # {
      #   name    = ""
      #   type    = ""
      #   ttl     = 300
      #   records = [""]
      # },
    ]
  },
}