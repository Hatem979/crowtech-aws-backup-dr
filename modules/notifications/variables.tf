variable "project_name" {
  description = "Project name"
  type        = string
}

variable "notification_email" {
  description = "Email address for backup notifications"
  type        = string
}

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
}