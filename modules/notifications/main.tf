resource "aws_sns_topic" "backup_alerts" {
  name = "${var.project_name}-backup-alerts"

  tags = var.common_tags
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.backup_alerts.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

resource "aws_cloudwatch_event_rule" "backup_event_rule_completed" {
  name        = "${var.project_name}-backup-completed"
  description = "Detect successful AWS Backup jobs"

  event_pattern = jsonencode({
    source        = ["aws.backup"]
    "detail-type" = ["Backup Job State Change"]

    detail = {
      state = ["COMPLETED"]
    }
  })

  tags = var.common_tags
}

resource "aws_cloudwatch_event_rule" "backup_event_rule_failed" {
  name        = "${var.project_name}-backup-failed"
  description = "Detect failed AWS Backup jobs"

  event_pattern = jsonencode({
    source        = ["aws.backup"]
    "detail-type" = ["Backup Job State Change"]

    detail = {
      state = ["FAILED"]
    }
  })

  tags = var.common_tags
}

data "aws_iam_policy_document" "sns_eventbridge" {
  statement {
    sid    = "AllowEventBridgePublish"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    actions = ["sns:Publish"]

    resources = [aws_sns_topic.backup_alerts.arn]

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"

      values = [
        aws_cloudwatch_event_rule.backup_event_rule_completed.arn,
        aws_cloudwatch_event_rule.backup_event_rule_failed.arn
      ]
    }
  }
}

resource "aws_sns_topic_policy" "backup_alerts_policy" {
  arn    = aws_sns_topic.backup_alerts.arn
  policy = data.aws_iam_policy_document.sns_eventbridge.json
}

resource "aws_cloudwatch_event_target" "backup_event_target_completed" {
  rule      = aws_cloudwatch_event_rule.backup_event_rule_completed.name
  target_id = "SendBackupCompletedToSNS"
  arn       = aws_sns_topic.backup_alerts.arn

  depends_on = [aws_sns_topic_policy.backup_alerts_policy]
}

resource "aws_cloudwatch_event_target" "backup_event_target_failed" {
  rule      = aws_cloudwatch_event_rule.backup_event_rule_failed.name
  target_id = "SendBackupFailedToSNS"
  arn       = aws_sns_topic.backup_alerts.arn

  depends_on = [aws_sns_topic_policy.backup_alerts_policy]
}

