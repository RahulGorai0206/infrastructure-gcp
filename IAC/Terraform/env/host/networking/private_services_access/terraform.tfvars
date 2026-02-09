project_id = "rahul-management"
psa_config = {
  "psa-01" = {
    project_id    = "rahul-management"
    psa_name      = "dev-sql-01-psa"
    vpc_network   = "dev-main-vpc"
    vpc_address   = "10.1.120.0"
    prefix_length = 22
    # Add this line and set to true for the first entry of the VPC
    create_connection = true
  },
  "psa-02" = {
    project_id    = "rahul-management"
    psa_name      = "dev-redis-01-psa"
    vpc_network   = "dev-main-vpc"
    vpc_address   = "10.1.124.0"
    prefix_length = 22
    # Add this line and set to false for subsequent entries for the same VPC
    create_connection = false
  },
  "psa-03" = {
    project_id        = "rahul-management"
    psa_name          = "prod-us-sql-01-psa"
    vpc_network       = "prod-us-main-vpc"
    vpc_address       = "10.2.120.0" #please provide the internal IP which is NOT in range with the subnet CIDR
    prefix_length     = "22"
    create_connection = true
  },
  "psa-04" = {
    project_id        = "rahul-management"
    psa_name          = "prod-us-redis-01-psa"
    vpc_network       = "prod-us-main-vpc"
    vpc_address       = "10.2.124.0" #please provide the internal IP which is NOT in range with the subnet CIDR
    prefix_length     = "22"
    create_connection = false
  },
  "psa-05" = {
    project_id        = "rahul-management"
    psa_name          = "prod-eu-sql-01-psa"
    vpc_network       = "prod-eu-main-vpc"
    vpc_address       = "10.3.120.0" #please provide the internal IP which is NOT in range with the subnet CIDR
    prefix_length     = "22"
    create_connection = true
  },
  "psa-06" = {
    project_id        = "rahul-management"
    psa_name          = "prod-eu-redis-01-psa"
    vpc_network       = "prod-eu-main-vpc"
    vpc_address       = "10.3.124.0" #please provide the internal IP which is NOT in range with the subnet CIDR
    prefix_length     = "22"
    create_connection = false
  }
}
