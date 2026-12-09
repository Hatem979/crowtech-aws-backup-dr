resource "aws_s3_bucket" "company_data" {
  bucket        = var.bucket_name
  force_destroy = true
  lifecycle {
    prevent_destroy = false
  }

  tags = merge(var.common_tags, {
    Name = "CrowTech-company-data"
  })
}

resource "aws_s3_bucket_versioning" "company_data_versioning" {
  bucket = aws_s3_bucket.company_data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "company_data_encryption" {
  bucket = aws_s3_bucket.company_data.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "company_data_public_access" {
  bucket                  = aws_s3_bucket.company_data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "company_data_lifecycle" {
  bucket = aws_s3_bucket.company_data.id
  rule {
    id     = "company_data_lifecycle"
    status = "Enabled"
    filter {}
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
    expiration {
      expired_object_delete_marker = true
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
  depends_on = [aws_s3_bucket_versioning.company_data_versioning]
}