project_id = "rahul-management"
psa_config = {
  "psa-01" = {
    project_id        = "rahul-management"
    psa_name          = "prod-us-sql-01-psa"
    vpc_network       = "prod-us-main-vpc"
    vpc_address       = "10.2.120.0" #please provide the internal IP which is NOT in range with the subnet CIDR
    prefix_length     = "22"
    create_connection = true
  },
  "psa-02" = {
    project_id        = "rahul-management"
    psa_name          = "prod-us-redis-01-psa"
    vpc_network       = "prod-us-main-vpc"
    vpc_address       = "10.2.124.0" #please provide the internal IP which is NOT in range with the subnet CIDR
    prefix_length     = "22"
    create_connection = false
  }
}
