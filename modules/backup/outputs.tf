output "backup_vault_name" {
  value       = aws_backup_vault.backup_vault.name
  description = "The name of the backup vault"
}

output "backup_vault_arn" {
  value       = aws_backup_vault.backup_vault.arn
  description = "The ARN of the backup vault"
}

output "ec2_backup_plan_id" {
  value       = aws_backup_plan.ec2_backup_plan.id
  description = "The ID of the EC2 backup plan"
}

output "s3_backup_plan_id" {
  value       = aws_backup_plan.s3_backup_plan.id
  description = "The ID of the S3 backup plan"
}

output "backup_iam_role_arn" {
  value       = aws_iam_role.backup_role.arn
  description = "The ARN of the IAM role used for backup"
}
