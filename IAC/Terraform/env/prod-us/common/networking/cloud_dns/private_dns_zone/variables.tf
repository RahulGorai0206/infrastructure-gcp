# /*
#  * Copyright 2022 Google LLC. 
#  * 
#  * This software is provided as-is, without warranty or representation for any use or purpose. 
#  * Your use of it is subject to your agreement with Google.
#  */

variable "dns_private_zones" {
  description = "The details of the Cloud DNS private zones."
  type = map(object({
    name                               = string,
    description                        = string,
    domain                             = string,
    private_visibility_config_networks = list(string),
    recordsets = list(object({
      name    = string
      type    = string
      ttl     = number
      records = list(string)
    }))
    labels = map(string)
  }))
  default = {
    dns_private_zone = {
      name                               = ""
      description                        = ""
      domain                             = ""
      private_visibility_config_networks = []
      recordsets                         = []
      labels                             = {}
    }
  }
}


variable "host_project_id" {
  description = "Project ID in which recod set will get created"
  type        = string
}

variable "region" {
  type        = string
  description = "Name of region to create resources"
}

