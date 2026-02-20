resource "google_project_iam_member" "instance_logging" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${var.instance_service_account}"
}

resource "google_project_iam_member" "instance_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${var.instance_service_account}"
}

resource "google_project_iam_member" "sql_client" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${var.instance_service_account}"
}

resource "google_storage_bucket_iam_member" "bucket_object_admin" {
  bucket = var.static_bucket_name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.instance_service_account}"
}
