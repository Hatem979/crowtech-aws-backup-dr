variable "project_name" {
  description = "The name of the project where the KMS key will be created."
  type        = string
}

variable "common_tags" {
  description = "A map of tags to apply to all resources"
  type        = map(string)
}

