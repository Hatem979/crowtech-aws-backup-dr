data "aws_iam_policy_document" "backup_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "backup_role" {
  name               = "${var.project_name}-backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role.json
  tags               = var.common_tags
}

locals {
  backup_policy_arn = [
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup",
    "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores",
    "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForS3Backup",
    "arn:aws:iam::aws:policy/AWSBackupServiceRolePolicyForS3Restore"
  ]
}

resource "aws_iam_role_policy_attachment" "backup_role_policy_attachment" {
  for_each   = toset(local.backup_policy_arn)
  role       = aws_iam_role.backup_role.name
  policy_arn = each.value
}

data "aws_iam_policy_document" "kms_backup_access" {
  statement {
    sid    = "AllowBackupVaultKeyUsage"
    effect = "Allow"

    actions = [
      "kms:DescribeKey",
      "kms:GenerateDataKey",
      "kms:Decrypt"
    ]

    resources = [var.vault_key_arn]
  }

  statement {
    sid    = "AllowBackupGrantCreation"
    effect = "Allow"

    actions = [
      "kms:CreateGrant"
    ]

    resources = [var.vault_key_arn]

    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }
}

resource "aws_iam_role_policy" "kms_backup_access" {
  name   = "${var.project_name}-kms-backup-access"
  role   = aws_iam_role.backup_role.id
  policy = data.aws_iam_policy_document.kms_backup_access.json
}

resource "aws_backup_vault" "backup_vault" {
  name        = "${var.project_name}-backup-vault"
  kms_key_arn = var.vault_key_arn
  tags        = merge(var.common_tags, { "Name" = "${var.project_name}-backup-vault" })
}

resource "aws_backup_plan" "ec2_backup_plan" {
  name = "${var.project_name}-ec2-backup-plan"

  rule {
    rule_name         = "daily-ec2-backup"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 5 * * ? *)" # Daily at 5 AM UTC
    lifecycle {
      delete_after = 7
    }
  }
  rule {
    rule_name         = "weekly-ec2-backup"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 6 ? * SUN *)" # Weekly on Sunday at 6 AM UTC
    lifecycle {
      delete_after = 28
    }
  }

  tags = var.common_tags
}

resource "aws_backup_plan" "s3_backup_plan" {
  name = "${var.project_name}-s3-backup-plan"

  rule {
    rule_name         = "daily-s3-backup"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 7 * * ? *)" # Daily at 7 AM UTC
    lifecycle {
      delete_after = 7
    }
  }
  rule {
    rule_name         = "weekly-s3-backup"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 7 ? * * *)"
    lifecycle {
      delete_after = 7
    }
  }

  tags = var.common_tags
}

resource "aws_backup_selection" "ec2_backup_selection" {
  name         = "${var.project_name}-ec2-backup-selection"
  iam_role_arn = aws_iam_role.backup_role.arn
  plan_id      = aws_backup_plan.ec2_backup_plan.id

  resources = [
    "arn:aws:ec2:*:*:instance/*"
  ]

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "true"
  }
  depends_on = [aws_iam_role_policy_attachment.backup_role_policy_attachment,
  aws_iam_role_policy.kms_backup_access]
}

resource "aws_backup_selection" "s3_backup_selection" {
  name         = "${var.project_name}-s3-backup-selection"
  iam_role_arn = aws_iam_role.backup_role.arn
  plan_id      = aws_backup_plan.s3_backup_plan.id

  resources = [
    var.s3_bucket_name
  ]

  depends_on = [aws_iam_role_policy_attachment.backup_role_policy_attachment,
  aws_iam_role_policy.kms_backup_access]
}
