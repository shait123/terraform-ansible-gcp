variable "name_prefix" { type = string }
variable "region" { type = string }
variable "vpc_cidr" { type = string }
variable "public_subnet_cidr" { type = string }
variable "private_subnet_cidr" { type = string }
variable "allowed_ssh_cidrs" { type = list(string) }
variable "frontend_source_ranges" { type = list(string) }
