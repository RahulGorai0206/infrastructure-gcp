project_id = "rahul-production-us"

tag_definitions = {
  "prod-us-bucket-allow-object-access" = {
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
