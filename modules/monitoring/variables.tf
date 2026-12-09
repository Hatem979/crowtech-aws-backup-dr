variable "project_name" {
  description = "Project name"
  type        = string
}

variable "aws_region" {
  description = "AWS region for monitoring"
  type        = string
}

variable "backup_vault_name" {
  description = "AWS Backup Vault name to monitor"
  type        = string
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  type        = string
}

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
}
