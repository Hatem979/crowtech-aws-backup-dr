resource "aws_cloudwatch_metric_alarm" "backup_failure" {
  alarm_name        = "${var.project_name}-backup-failure-alarm"
  alarm_description = "Triggers when an AWS Backup job fails"

  namespace   = "AWS/Backup"
  metric_name = "NumberOfBackupJobsFailed"

  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"

  dimensions = {
    BackupVaultName = var.backup_vault_name
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [
    var.sns_topic_arn
  ]

  ok_actions = [
    var.sns_topic_arn
  ]

  tags = var.common_tags
}

resource "aws_cloudwatch_dashboard" "backup_dashboard" {
  dashboard_name = "${var.project_name}-backup-monitoring"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title   = "Backup Jobs Completed"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 300

          metrics = [
            [
              "AWS/Backup",
              "NumberOfBackupJobsCompleted",
              "BackupVaultName",
              var.backup_vault_name
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title   = "Backup Jobs Failed"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 300

          metrics = [
            [
              "AWS/Backup",
              "NumberOfBackupJobsFailed",
              "BackupVaultName",
              var.backup_vault_name
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title   = "Completed Recovery Points"
          region  = var.aws_region
          view    = "timeSeries"
          stacked = false
          period  = 300

          metrics = [
            [
              "AWS/Backup",
              "NumberOfRecoveryPointsCompleted",
              "BackupVaultName",
              var.backup_vault_name
            ]
          ]
        }
      }
    ]
  })
}

