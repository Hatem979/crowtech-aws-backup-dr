variable "aws_region" {
  description = "AWS region for the project"
  type        = string
}

variable "project_name" {
  description = "The name of the project"
  type        = string
  default     = "crowtech-backup-dr"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "Availability zone for the resources"
  type        = string
}

variable "instance_type" {
  description = "The type of EC2 instance to use"
  type        = string
  default     = "t3.micro"
}

variable "admin_cidr" {
  description = "Public IP allowed to access EC2 through SSH"
  type        = string
}

variable "public_key_path" {
  description = "Path to the public key for SSH access"
  type        = string
}

variable "notification_email" {
  description = "Email address for backup notifications"
  type        = string
}