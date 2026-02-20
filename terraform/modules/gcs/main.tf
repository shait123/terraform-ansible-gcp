resource "random_id" "suffix" {
  byte_length = 4
}

resource "google_storage_bucket" "static" {
  name                        = "${var.name_prefix}-static-${random_id.suffix.hex}"
  location                    = var.region
  force_destroy               = false
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  labels = var.labels
}
