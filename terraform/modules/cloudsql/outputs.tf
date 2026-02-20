output "db_connection_name" {
  value = google_sql_database_instance.mysql.connection_name
}

output "db_private_ip" {
  value = google_sql_database_instance.mysql.private_ip_address
}

output "db_name" {
  value = google_sql_database.app.name
}

output "db_user" {
  value = google_sql_user.app.name
}

output "db_password" {
  value     = random_password.db_password.result
  sensitive = true
}
