output "sns_topic_arn" {
  description = "Backup notifications SNS topic ARN"
  value       = aws_sns_topic.backup_alerts.arn
}

output "sns_topic_name" {
  description = "Backup notifications SNS topic name"
  value       = aws_sns_topic.backup_alerts.name
}

output "notification_email" {
  description = "Notification email address"
  value       = var.notification_email
}