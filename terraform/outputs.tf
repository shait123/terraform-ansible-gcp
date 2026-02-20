output "frontend_public_ip" {
  value       = module.compute.frontend_public_ip
  description = "Public IP address of frontend VM"
}

output "backend_private_ip" {
  value       = module.compute.backend_private_ip
  description = "Private IP address of backend VM"
}

output "static_bucket_name" {
  value       = module.gcs.static_bucket_name
  description = "GCS bucket for static assets"
}

output "cloudsql_private_ip" {
  value       = module.cloudsql.db_private_ip
  description = "Private IP of Cloud SQL instance"
}

output "ansible_inventory_hint" {
  value       = "Use terraform output -json to generate inventory dynamically"
  description = "Hint for Ansible inventory generation"
}
