variable "name_prefix" { type = string }
variable "zone" { type = string }
variable "frontend_machine_type" { type = string }
variable "backend_machine_type" { type = string }
variable "public_subnet_self_link" { type = string }
variable "private_subnet_self_link" { type = string }
variable "instance_service_account" { type = string }
variable "labels" { type = map(string) }
