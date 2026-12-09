output "instance_id" {
  value = aws_instance.backup_server.id
}

output "instance_public_ip" {
  value = aws_instance.backup_server.public_ip
}

output "security_group_id" {
  value = aws_security_group.ssh_access.id
}

output "ebs_volume_id" {
  value = aws_ebs_volume.backup_volume.id
}

output "key_pair_name" {
  value = aws_key_pair.ssh_key.key_name
}