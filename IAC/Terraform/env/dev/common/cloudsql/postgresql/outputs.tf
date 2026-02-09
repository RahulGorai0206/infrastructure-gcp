/**
 * Copyright 2023 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/******************************************
  Outputs of Postgresql
 *****************************************/

output "postgresql_instance" {
  description = "Details for the Cloud SQL Instance"
  value       = module.postgresql_instance
  sensitive   = true
}

output "postgresql_instance_ip" {
  description = "The private IP address of the PostgreSQL instance."
  value       = module.postgresql_instance.postgresql_common_service_01.private_ip_address
}

# output "postgresql_dns_fqdn" {
#   description = "The fully qualified domain name (FQDN) of the A record."
#   value       = cloudflare_dns_record.postgesql_a_records.hostname
# }