output "created_a_records" {
  description = "List of created DNS record names"
  value = [
    for record in cloudflare_dns_record.cloudsql_a_records : {
      name    = record.name
      content = record.content
    }
  ]
}

