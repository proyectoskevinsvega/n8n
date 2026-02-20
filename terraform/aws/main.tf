# =============================================================================
# terraform/aws/main.tf — Servidor n8n en AWS EC2
# =============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # backend "s3" {
  #   bucket = "mi-terraform-state"
  #   key    = "n8n/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "aws" {
  region = var.region
  # AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY
}

# ── AMI Ubuntu 22.04 ──────────────────────────────────────────────────────────

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ── VPC ──────────────────────────────────────────────────────────────────────

resource "aws_vpc" "n8n" {
  cidr_block           = "10.1.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = merge(var.tags, { Name = "vpc-n8n" })
}

resource "aws_internet_gateway" "n8n" {
  vpc_id = aws_vpc.n8n.id
  tags   = merge(var.tags, { Name = "igw-n8n" })
}

resource "aws_subnet" "n8n" {
  vpc_id                  = aws_vpc.n8n.id
  cidr_block              = "10.1.1.0/24"
  map_public_ip_on_launch = true
  tags                    = merge(var.tags, { Name = "subnet-n8n" })
}

resource "aws_route_table" "n8n" {
  vpc_id = aws_vpc.n8n.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.n8n.id
  }
  tags = merge(var.tags, { Name = "rtb-n8n" })
}

resource "aws_route_table_association" "n8n" {
  subnet_id      = aws_subnet.n8n.id
  route_table_id = aws_route_table.n8n.id
}

# ── Security Group ────────────────────────────────────────────────────────────

resource "aws_security_group" "n8n" {
  name        = "sg-n8n"
  description = "n8n server — solo SSH y Tailscale, n8n via red privada"
  vpc_id      = aws_vpc.n8n.id
  tags        = merge(var.tags, { Name = "sg-n8n" })

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidr
  }

  ingress {
    description = "WireGuard Tailscale"
    from_port   = 41641
    to_port     = 41641
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Puerto 5678 NO incluido — accesible solo via Tailscale
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ── EC2 Instance ──────────────────────────────────────────────────────────────

resource "aws_instance" "n8n" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.n8n.id
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.n8n.id]

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size_gb
    delete_on_termination = true
    encrypted             = true
  }

  user_data = templatefile("${path.module}/../cloud-init.sh", {
    headscale_url      = var.headscale_url
    headscale_auth_key = var.headscale_auth_key
    node_name          = "n8n-server-aws"
  })

  tags = merge(var.tags, { Name = "ec2-n8n-server" })
}
