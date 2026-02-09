project_id = "rahul-management"

nat_gateway = {
  nat_01 = {
    project_id   = "rahul-management"
    region       = "us-east4"
    vpc_name     = "prod-us-main-vpc"
    nat_name     = "prod-us-01-us-east4-nat"
    router_name  = "prod-us-01-us-east4-cr"
    address_name = "prod-us-natgw-us-east4-01-ext-ip"
  }
}



