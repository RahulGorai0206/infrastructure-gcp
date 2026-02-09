project_id = "rahul-management"
region     = "us-east4"

firewall_rules = [
  {
    network       = "dev-main-vpc"
    name          = "dev-iap-tcp-22-allow-rule"
    protocol      = "tcp"
    ports         = ["22"]
    source_ranges = ["35.235.240.0/20"]
    source_tags   = []
    target_tags   = ["allow-iap-access"]
  },
  {
    network       = "prod-eu-main-vpc"
    name          = "prod-eu-iap-tcp-22-allow-rule"
    protocol      = "tcp"
    ports         = ["22"]
    source_ranges = ["35.235.240.0/20"]
    source_tags   = []
    target_tags   = ["allow-iap-access"]
  },
  {
    network       = "prod-us-main-vpc"
    name          = "prod-us-iap-tcp-22-allow-rule"
    protocol      = "tcp"
    ports         = ["22"]
    source_ranges = ["35.235.240.0/20"]
    source_tags   = []
    target_tags   = ["allow-iap-access"]
  },
  # DataProc Serverless Internal Communication Rules
  # Required for DataProc serverless batch jobs to allow internal VM communication
  # between Spark workers and master nodes on all ports and protocols
  # See: https://cloud.google.com/dataproc-serverless/docs/concepts/network
  {
    network       = "dev-main-vpc"
    name          = "dev-dataproc-internal-tcp-allow-rule"
    protocol      = "tcp"
    ports         = ["1-65535"]
    source_ranges = ["10.1.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  {
    network       = "dev-main-vpc"
    name          = "dev-dataproc-internal-udp-allow-rule"
    protocol      = "udp"
    ports         = ["1-65535"]
    source_ranges = ["10.1.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  {
    network       = "dev-main-vpc"
    name          = "dev-dataproc-internal-icmp-allow-rule"
    protocol      = "icmp"
    ports         = []
    source_ranges = ["10.1.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  # DataProc Serverless Internal Communication Rules for Prod US
  {
    network       = "prod-us-main-vpc"
    name          = "prod-us-dataproc-internal-tcp-allow-rule"
    protocol      = "tcp"
    ports         = ["1-65535"]
    source_ranges = ["10.2.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  {
    network       = "prod-us-main-vpc"
    name          = "prod-us-dataproc-internal-udp-allow-rule"
    protocol      = "udp"
    ports         = ["1-65535"]
    source_ranges = ["10.2.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  {
    network       = "prod-us-main-vpc"
    name          = "prod-us-dataproc-internal-icmp-allow-rule"
    protocol      = "icmp"
    ports         = []
    source_ranges = ["10.2.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  # DataProc Serverless Internal Communication Rules for Prod EU
  {
    network       = "prod-eu-main-vpc"
    name          = "prod-eu-dataproc-internal-tcp-allow-rule"
    protocol      = "tcp"
    ports         = ["1-65535"]
    source_ranges = ["10.3.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  {
    network       = "prod-eu-main-vpc"
    name          = "prod-eu-dataproc-internal-udp-allow-rule"
    protocol      = "udp"
    ports         = ["1-65535"]
    source_ranges = ["10.3.0.0/20"]
    source_tags   = []
    target_tags   = []
  },
  {
    network       = "prod-eu-main-vpc"
    name          = "prod-eu-dataproc-internal-icmp-allow-rule"
    protocol      = "icmp"
    ports         = []
    source_ranges = ["10.3.0.0/20"]
    source_tags   = []
    target_tags   = []
  }
]
