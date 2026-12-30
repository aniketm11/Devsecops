# Get the default VPC

data "aws_vpc" "default" {
  default = true
}

# Get subnets belonging to the default VPC

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Security Group

resource "aws_security_group" "devsecops_sg" {
  name        = "${var.project_name}-sg"
  description = "Security group for DevSecOps Jenkins project"
  vpc_id      = data.aws_vpc.default.id

  # SSH access

  ingress {
    description = "SSH access from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  # Jenkins dashboard

  ingress {
    description = "Jenkins web access"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.allowed_web_cidr]
  }

  # Kubernetes application NodePort

  ingress {
    description = "Secure Shop application"
    from_port   = 30080
    to_port     = 30080
    protocol    = "tcp"
    cidr_blocks = [var.allowed_web_cidr]
  }

  # Outbound internet access

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-sg"
    Environment = "Learning"
    Project     = var.project_name
  }
}

# EC2 Instance

resource "aws_instance" "devsecops_server" {
  ami           = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  subnet_id              = sort(data.aws_subnets.default.ids)[0]
  vpc_security_group_ids = [aws_security_group.devsecops_sg.id]

  associate_public_ip_address = true

  # Root EBS volume

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  # Install software during first boot

  user_data = file("${path.module}/../scripts/bootstrap.sh")

  user_data_replace_on_change = true

  # Require IMDSv2

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name        = "${var.project_name}-ubuntu"
    Environment = "Learning"
    Project     = var.project_name
  }

  depends_on = [
    aws_security_group.devsecops_sg
  ]
}