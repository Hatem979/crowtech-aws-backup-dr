variable "project_name" {
  type = string
}

variable "vault_key_arn" {
  description = "KMS key ARN used to encrypt the backup vault"
  type        = string
}

variable "s3_bucket_name" {
  description = "S3 bucket ARN to be protected"
  type        = string
}

variable "common_tags" {
  description = "A map of tags to apply to all resources"
  type        = map(string)
}