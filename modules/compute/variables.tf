variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "admin_cidr" {
  type = string
}

variable "public_key_path" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "availability_zone" {
  type = string
}

variable "common_tags" {
  type        = map(string)
  description = "Tags to apply to the compute resources"
}
