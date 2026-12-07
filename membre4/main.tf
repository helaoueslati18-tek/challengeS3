terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

 backend "s3" {
     bucket       = "terraform-g6-state-2026"
     key          = "hanine_hosni/terraform.tfstate"
     region       = "us-east-1"
     profile      = "terraform-lab"
     encrypt      = true
     use_lockfile = true
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "terraform-lab"
}

# ============================================================
# S3 bucket for remote Terraform state
# ============================================================
resource "aws_s3_bucket" "tfstate" {
  bucket              = "terraform-g6-state-2026"
  force_destroy       = true
  object_lock_enabled = false

  tags = {
    Name = "tfstate-g6"
  }

  lifecycle {
    ignore_changes = [
      object_lock_configuration,
    ]
  }
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls        = true
  block_public_policy     = true
  ignore_public_acls       = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# ============================================================
# Prerequisite: VPC (needed by the Security Group)
# ============================================================
resource "aws_vpc" "vpc_a" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "myvpc-a"
    team = "prod"
  }
}

# ============================================================
# Resource 1: Security Group
# ============================================================
resource "aws_security_group" "sg_a" {
  name        = "allow_http_and_ssh"
  description = "Allow http and ssh inbound traffic"
  vpc_id      = aws_vpc.vpc_a.id

  tags = {
    Name = "allow-http-and-ssh"
  }
}

# ============================================================
# Resource 2: Ingress rules (HTTP + SSH)
# ============================================================
resource "aws_vpc_security_group_ingress_rule" "ing_http_a" {
  security_group_id = aws_security_group.sg_a.id
  cidr_ipv4         = aws_vpc.vpc_a.cidr_block
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "ing_ssh_a" {
  security_group_id = aws_security_group.sg_a.id
  cidr_ipv4         = aws_vpc.vpc_a.cidr_block
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}