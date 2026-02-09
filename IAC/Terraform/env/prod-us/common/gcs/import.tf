import {
  to = module.gcs_bucket["gcp-rahul-tickets-us-east4-production"].google_storage_bucket.bucket
  id = "rahul-production-us/gcp-rahul-tickets-us-east4-production"
}

import {
  to = module.gcs_bucket["prod-us-tf-state-us-east4-gcs"].google_storage_bucket.bucket
  id = "rahul-production-us/prod-us-tf-state-us-east4-gcs"
}

import {
  to = module.gcs_bucket["gcp-landfill-entity-fetcher-results-bucket-production-us-east4"].google_storage_bucket.bucket
  id = "rahul-production-us/gcp-landfill-entity-fetcher-results-bucket-production-us-east4"
}

import {
  to = module.gcs_bucket["gcp-badge-presence-collector-us-east4-production"].google_storage_bucket.bucket
  id = "rahul-production-us/gcp-badge-presence-collector-us-east4-production"
}

import {
  to = module.gcs_bucket["gcp-rahul-guest-ui-production"].google_storage_bucket.bucket
  id = "rahul-production-us/gcp-rahul-guest-ui-production"
}

import {
  to = module.gcs_bucket["gcp-rahul-guest-ui-production"].google_tags_location_tag_binding.bucket_tag_bindings["tagValues/281480818965129"]
  id = "us-east4/tagBindings/%2F%2Fstorage.googleapis.com%2Fprojects%2F_%2Fbuckets%2Fgcp-rahul-guest-ui-production/tagValues/281480818965129"
}
