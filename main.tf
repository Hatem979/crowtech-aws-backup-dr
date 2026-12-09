data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }
  company_data_bucket_name = "${var.project_name}-${var.environment}-company-data"
}

module "network" {
  source = "./modules/network"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  availability_zone  = var.availability_zone
  common_tags        = local.common_tags
}

module "compute" {
  source            = "./modules/compute"
  project_name      = var.project_name
  environment       = var.environment
  instance_type     = var.instance_type
  public_key_path   = var.public_key_path
  vpc_id            = module.network.vpc_id
  subnet_id         = module.network.public_subnet_id
  availability_zone = var.availability_zone
  admin_cidr        = var.admin_cidr
  common_tags       = local.common_tags
}

module "storage" {
  source      = "./modules/storage"
  bucket_name = local.company_data_bucket_name
  common_tags = local.common_tags
}

module "kms" {
  source       = "./modules/kms"
  project_name = var.project_name
  common_tags  = local.common_tags
}

module "backup" {
  source         = "./modules/backup"
  project_name   = var.project_name
  vault_key_arn  = module.kms.key_arn
  s3_bucket_name = module.storage.bucket_arn
  common_tags    = local.common_tags
}

module "notifications" {
  source = "./modules/notifications"

  project_name       = var.project_name
  notification_email = var.notification_email
  common_tags        = local.common_tags
}

module "monitoring" {
  source = "./modules/monitoring"

  project_name      = var.project_name
  aws_region        = var.aws_region
  backup_vault_name = module.backup.backup_vault_name
  sns_topic_arn     = module.notifications.sns_topic_arn

  common_tags = local.common_tags
}