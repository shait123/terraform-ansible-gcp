resource "google_compute_instance" "frontend" {
  name         = "${var.name_prefix}-frontend"
  machine_type = var.frontend_machine_type
  zone         = var.zone

  tags = ["frontend", "ssh-enabled"]

  boot_disk {
    initialize_params {
      image = "projects/debian-cloud/global/images/family/debian-12"
      size  = 20
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = var.public_subnet_self_link
    access_config {}
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  service_account {
    email  = var.instance_service_account
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  labels = var.labels
}

resource "google_compute_instance" "backend" {
  name         = "${var.name_prefix}-backend"
  machine_type = var.backend_machine_type
  zone         = var.zone

  tags = ["backend", "ssh-enabled"]

  boot_disk {
    initialize_params {
      image = "projects/debian-cloud/global/images/family/debian-12"
      size  = 20
      type  = "pd-balanced"
    }
  }

  network_interface {
    subnetwork = var.private_subnet_self_link
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  service_account {
    email  = var.instance_service_account
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  labels = var.labels
}
