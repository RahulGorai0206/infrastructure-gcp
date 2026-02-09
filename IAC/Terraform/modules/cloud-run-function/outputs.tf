# Copyright 2025 Rahul Powered
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

output "name" {
  description = "The name of the cloud run service."
  value       = google_cloud_run_v2_service.main.name
}

output "id" {
  description = "The ID of the cloud run service."
  value       = google_cloud_run_v2_service.main.id
}

output "uri" {
  description = "The URI of the cloud run service."
  value       = google_cloud_run_v2_service.main.uri
}

output "location" {
  description = "The Location of the cloud run service."
  value       = google_cloud_run_v2_service.main.location
}

output "service_account_email" {
  description = "The service account email of the service."
  value       = local.service_account_email
}

output "latest_revision" {
  description = "The name of the latest revision."
  value       = google_cloud_run_v2_service.main.latest_ready_revision
}
