output "frontend_public_ip" {
  value = google_compute_instance.frontend.network_interface[0].access_config[0].nat_ip
}

output "backend_private_ip" {
  value = google_compute_instance.backend.network_interface[0].network_ip
}

output "frontend_instance_name" {
  value = google_compute_instance.frontend.name
}

output "backend_instance_name" {
  value = google_compute_instance.backend.name
}
