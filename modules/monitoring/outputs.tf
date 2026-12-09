output "backup_failure_alarm_arn" {
  description = "CloudWatch Backup Failure Alarm ARN"
  value       = aws_cloudwatch_metric_alarm.backup_failure.arn
}

output "backup_dashboard_name" {
  description = "CloudWatch Dashboard name"
  value       = aws_cloudwatch_dashboard.backup_dashboard.dashboard_name
}

output "backup_dashboard_arn" {
  description = "CloudWatch Dashboard ARN"
  value       = aws_cloudwatch_dashboard.backup_dashboard.dashboard_arn
}