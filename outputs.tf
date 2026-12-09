output "aws_account_id" {
  value       = data.aws_caller_identity.current.account_id
  description = "The AWS account ID"
}

output "aws_region" {
  value       = data.aws_region.current.region
  description = "The AWS region"
}

output "aws_user_arn" {
  value       = data.aws_caller_identity.current.arn
  description = "The ARN of the current IAM user"
}

output "vpc_id" {
  value       = module.network.vpc_id
  description = "The ID of the VPC"
}

output "public_subnet_id" {
  value       = module.network.public_subnet_id
  description = "The ID of the public subnet"
}

output "backup_server_instance_id" {
  value       = module.compute.instance_id
  description = "The ID of the backup server instance"
}

output "backup_server_public_ip" {
  value       = module.compute.instance_public_ip
  description = "The public IP address of the backup server"
}

output "backup_volume_id" {
  value       = module.compute.ebs_volume_id
  description = "The ID of the backup EBS volume"
}

output "backup_security_group_id" {
  value       = module.compute.security_group_id
  description = "The ID of the backup server security group"
}

output "company_data_bucket_name" {
  value       = module.storage.bucket_id
  description = "The name of the company data S3 bucket"
}

output "company_data_bucket_arn" {
  value       = module.storage.bucket_arn
  description = "The ARN of the company data S3 bucket"
}

output "kms_key_id" {
  value       = module.kms.key_id
  description = "The ID of the KMS key"
}

output "kms_key_arn" {
  value       = module.kms.key_arn
  description = "The ARN of the KMS key"
}

output "kms_key_alias" {
  value       = module.kms.key_alias
  description = "The alias of the KMS key"
}

output "backup_vault_name" {
  value       = module.backup.backup_vault_name
  description = "The name of the backup vault"
}

output "backup_vault_arn" {
  value       = module.backup.backup_vault_arn
  description = "The ARN of the backup vault"
}

output "ec2_backup_plan_id" {
  value       = module.backup.ec2_backup_plan_id
  description = "The ID of the EC2 backup plan"
}

output "s3_backup_plan_id" {
  value       = module.backup.s3_backup_plan_id
  description = "The ID of the S3 backup plan"
}

output "backup_iam_role_arn" {
  value       = module.backup.backup_iam_role_arn
  description = "The ARN of the IAM role used for backup"
}

output "backup_sns_topic_arn" {
  value = module.notifications.sns_topic_arn
}

output "backup_failure_alarm_arn" {
  value = module.monitoring.backup_failure_alarm_arn
}

output "backup_dashboard_name" {
  value = module.monitoring.backup_dashboard_name
}

output "backup_dashboard_arn" {
  value = module.monitoring.backup_dashboard_arn
}