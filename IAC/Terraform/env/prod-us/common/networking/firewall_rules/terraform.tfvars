project_id = "rahul-management"
region     = "us-east4"

firewall_rules = [
  {
    network       = "prod-us-main-vpc"
    name          = "prod-us-iap-tcp-22-allow-rule"
    protocol      = "tcp"
    ports         = ["22"]
    source_ranges = ["35.235.240.0/20"]
    source_tags   = []
    target_tags   = ["allow-iap-access"]
  }
]
