resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation"

  labels = {
    environment = "prod-us"
    purpose     = "graphql-federation-reservation"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation.id
  secret_data = "{}"
}

resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation_cron_activity_reminder_batch_cron" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation-cron-activity-reminder-batch-cron"

  labels = {
    environment = "prod-us"
    purpose     = "activity-reminder-batch-cron"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_cron_activity_reminder_batch_cron_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation_cron_activity_reminder_batch_cron.id
  secret_data = "{}"
}

resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation_mysql_ro" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation-mysql-ro"

  labels = {
    environment = "prod-us"
    purpose     = "graphql-federation-reservation"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_mysql_ro_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation_mysql_ro.id
  secret_data = "{}"
}

resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation_cron_activity_create_batch_cron" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation-cron-activity-create-batch-cron"

  labels = {
    environment = "prod-us"
    purpose     = "activity-create-batch-cron"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_cron_activity_create_batch_cron_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation_cron_activity_create_batch_cron.id
  secret_data = "{}"
}

resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation_cron_process_user_favorites_batch_cron" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation-cron-process-user-favorites-batch-cron"

  labels = {
    environment = "prod-us"
    purpose     = "reservation-user-favorites-batch-cron"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_cron_process_user_favorites_batch_cron_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation_cron_process_user_favorites_batch_cron.id
  secret_data = "{}"
}

resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation_cron_external_events_batch_cron" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation-cron-external-events-batch-cron"

  labels = {
    environment = "prod-us"
    purpose     = "external-events-batch-cron"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_cron_external_events_batch_cron_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation_cron_external_events_batch_cron.id
  secret_data = "{}"
}

resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation_cron_user_desk_score_batch_cron" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron"

  labels = {
    environment = "prod-us"
    purpose     = "user-desk-score-batch-cron"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_cron_user_desk_score_batch_cron_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation_cron_user_desk_score_batch_cron.id
  secret_data = "{}"
}

resource "google_secret_manager_secret" "prod_us_graphql_federation_reservation_cron_user_desk_score_batch_cron_mysql_rw" {
  project   = var.service_project_id
  secret_id = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron-mysql-rw"

  labels = {
    environment = "prod-us"
    purpose     = "user-desk-score-batch-cron"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_graphql_federation_reservation_cron_user_desk_score_batch_cron_mysql_rw_version" {
  secret      = google_secret_manager_secret.prod_us_graphql_federation_reservation_cron_user_desk_score_batch_cron_mysql_rw.id
  secret_data = "{}"
}
