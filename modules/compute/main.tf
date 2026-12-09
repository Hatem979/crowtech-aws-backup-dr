data "aws_ami" "latest" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "aws_key_pair" "ssh_key" {
  key_name   = "${var.project_name}-key"
  public_key = file(var.public_key_path)
  tags       = var.common_tags
}

resource "aws_security_group" "ssh_access" {
  name        = "${var.project_name}-sg"
  description = "SSH access to CrowTech Backup server"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-sg"
  })
}

resource "aws_instance" "backup_server" {
  ami                         = data.aws_ami.latest.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  key_name                    = aws_key_pair.ssh_key.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.ssh_access.id]

  root_block_device {
    volume_size           = 10
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = merge(var.common_tags, {
    Name   = "${var.project_name}"
    Backup = "enabled"
  })
}

resource "aws_ebs_volume" "backup_volume" {
  availability_zone = var.availability_zone
  size              = 5
  type              = "gp3"
  encrypted         = true
  tags = merge(var.common_tags, {
    Name = "${var.project_name}-volume"
  })
}

resource "aws_volume_attachment" "backup_volume_attachment" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.backup_volume.id
  instance_id = aws_instance.backup_server.id
}