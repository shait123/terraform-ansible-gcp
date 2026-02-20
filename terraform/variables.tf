variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name (dev/staging/prod)"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
}

variable "zone" {
  description = "GCP zone"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR block"
  type        = string
}

variable "private_subnet_cidr" {
  description = "Private subnet CIDR block"
  type        = string
}

variable "frontend_machine_type" {
  description = "Machine type for frontend instances"
  type        = string
  default     = "e2-medium"
}

variable "backend_machine_type" {
  description = "Machine type for backend instances"
  type        = string
  default     = "e2-medium"
}

variable "instance_service_account" {
  description = "Service account email attached to compute instances"
  type        = string
}

variable "cloudsql_tier" {
  description = "Cloud SQL instance tier"
  type        = string
  default     = "db-custom-2-4096"
}

variable "cloudsql_disk_size" {
  description = "Cloud SQL disk size in GB"
  type        = number
  default     = 50
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "appdb"
}

variable "db_user" {
  description = "Database username"
  type        = string
  default     = "appuser"
}

variable "allowed_ssh_cidrs" {
  description = "CIDR ranges allowed to SSH into hosts"
  type        = list(string)
  default     = []
}

variable "frontend_source_ranges" {
  description = "CIDR ranges allowed to access frontend over HTTP/HTTPS"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
