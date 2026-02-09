# /**
#  * Copyright 2018 Google LLC
#  *
#  * Licensed under the Apache License, Version 2.0 (the "License");
#  * you may not use this file except in compliance with the License.
#  * You may obtain a copy of the License at
#  *
#  *      http://www.apache.org/licenses/LICENSE-2.0
#  *
#  * Unless required by applicable law or agreed to in writing, software
#  * distributed under the License is distributed on an "AS IS" BASIS,
#  * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#  * See the License for the specific language governing permissions and
#  * limitations under the License.
#  */

module "pubsub" {
  source = "../../../../modules/pub-sub"

  project_id = var.service_project_id

  for_each                         = var.pubsub_config
  topic                            = each.value.topic_name
  topic_labels                     = each.value.topic_labels
  subscription_labels              = each.value.subscription_labels
  pull_subscriptions               = each.value.pull_subscriptions
  push_subscriptions               = each.value.push_subscriptions
  cloud_storage_subscriptions      = each.value.cloud_storage_subscriptions
  schema                           = each.value.schema
  topic_message_retention_duration = each.value.topic_message_retention_duration
}

