variable "bucket_name" {
  description = "The name of the S3 bucket to create"
  type        = string
}

variable "common_tags" {
  description = "A map of tags to apply to all resources"
  type        = map(string)
}
