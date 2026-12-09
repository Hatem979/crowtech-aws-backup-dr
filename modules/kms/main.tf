data "aws_caller_identity" "current" {}

resource "aws_kms_key" "backup_key" {
  description             = "${var.project_name} Backup encryption key"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Id" : "key-default-1",
    "Statement" : [
      {
        "Sid" : "Enable IAM User Permissions",
        "Effect" : "Allow",
        "Principal" : {
          "AWS" : "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        },
        "Action" : "kms:*",
        "Resource" : "*"
      }
    ]
  })

  tags = merge(
    var.common_tags,
    {
      "Name" = "${var.project_name}-backup-key"
    }
  )
}

resource "aws_kms_alias" "backup_key_alias" {
  name          = "alias/CrowTech-backup-key"
  target_key_id = aws_kms_key.backup_key.key_id
}