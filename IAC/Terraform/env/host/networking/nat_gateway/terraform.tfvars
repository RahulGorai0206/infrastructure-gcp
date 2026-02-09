project_id = "rahul-management"

nat_gateway = {
  nat_01 = {
    project_id   = "rahul-management"
    region       = "us-east4"
    vpc_name     = "dev-main-vpc"
    nat_name     = "dev-01-us-east4-nat"
    router_name  = "dev-01-us-east4-cr"
    address_name = "dev-natgw-us-east4-01-ext-ip"
  },
  nat_02 = {
    project_id   = "rahul-management"
    region       = "us-east4"
    vpc_name     = "prod-us-main-vpc"
    nat_name     = "prod-us-01-us-east4-nat"
    router_name  = "prod-us-01-us-east4-cr"
    address_name = "prod-us-natgw-us-east4-01-ext-ip"
  },
  nat_03 = {
    project_id   = "rahul-management"
    region       = "europe-west3"
    vpc_name     = "prod-eu-main-vpc"
    nat_name     = "prod-eu-01-eu-west3-nat"
    router_name  = "prod-eu-01-eu-west3-cr"
    address_name = "prod-eu-natgw-eu-west3-01-ext-ip"
  },
}



