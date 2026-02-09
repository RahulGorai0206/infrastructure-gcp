cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
service_project_id               = "rbn-development"

# GCS locations of state files
backend_state_bucket    = "dev-tf-state-us-east4-gcs"
mysql_state_prefix      = "gcp-deployment/terraform/env/dev/regions/us-east4/cloudsql/mysql"
postgresql_state_prefix = "gcp-deployment/terraform/env/dev/regions/us-east4/cloudsql/postgresql"

cloudsql_a_records = [
  {
    domain_name = "mysql-db-ro.rahuldev.co"
    ip_address  = "mysql_read_replica_ip"
    ttl         = 1
    proxied     = false
  },
  {
    domain_name = "mysql-db.rahuldev.co"
    ip_address  = "mysql_ip"
    ttl         = 1
    proxied     = false
  },
  {
    domain_name = "postgres-db.rahuldev.co"
    ip_address  = "postgresql_ip"
    ttl         = 1
    proxied     = false
  },
]