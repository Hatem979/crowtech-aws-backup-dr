output "vpc_id" {
  value       = aws_vpc.main_vpc.id
  description = "The ID of the VPC created"
}

output "public_subnet_id" {
  value       = aws_subnet.public_subnet.id
  description = "The ID of the public subnet created"
}

