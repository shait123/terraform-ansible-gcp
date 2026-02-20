locals {
  name_prefix = "${var.environment}-three-tier"
  common_labels = {
    environment = var.environment
    managed_by  = "terraform"
    stack       = "three-tier"
  }
}

module "network" {
  source = "./modules/network"

  name_prefix           = local.name_prefix
  region                = var.region
  vpc_cidr              = var.vpc_cidr
  public_subnet_cidr    = var.public_subnet_cidr
  private_subnet_cidr   = var.private_subnet_cidr
  allowed_ssh_cidrs     = var.allowed_ssh_cidrs
  frontend_source_ranges = var.frontend_source_ranges
}

module "compute" {
  source = "./modules/compute"

  name_prefix               = local.name_prefix
  zone                      = var.zone
  frontend_machine_type     = var.frontend_machine_type
  backend_machine_type      = var.backend_machine_type
  public_subnet_self_link   = module.network.public_subnet_self_link
  private_subnet_self_link  = module.network.private_subnet_self_link
  instance_service_account  = var.instance_service_account
  labels                    = local.common_labels
}

module "cloudsql" {
  source = "./modules/cloudsql"

  name_prefix             = local.name_prefix
  region                  = var.region
  cloudsql_tier           = var.cloudsql_tier
  cloudsql_disk_size      = var.cloudsql_disk_size
  db_name                 = var.db_name
  db_user                 = var.db_user
}

module "gcs" {
  source = "./modules/gcs"

  name_prefix = local.name_prefix
  region      = var.region
  labels      = local.common_labels
}

module "iam" {
  source = "./modules/iam"

  project_id              = var.project_id
  static_bucket_name      = module.gcs.static_bucket_name
  instance_service_account = var.instance_service_account
}
