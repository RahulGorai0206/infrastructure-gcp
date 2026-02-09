project_id = "rahul-production-eu"

tag_definitions = {
  "prod-eu-bucket-allow-object-access" = {
    description = "Whether to allow all reader access to a specific object or not in the tagged bucket."
    values = [
      {
        short_name  = "false"
        description = null
      },
      {
        short_name  = "true"
        description = null
      }
    ]
  },
}
