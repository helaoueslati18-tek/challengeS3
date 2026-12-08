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
    key          = "Hamrouni/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "terraform-lab"
}

# Recuperer le VPC
data "aws_vpc" "vpc_a" {
  filter {
    name   = "tag:Name"
    values = ["myvpc-a"]
  }
}

# Creation du Subnet
resource "aws_subnet" "subnet_a" {
  vpc_id     = data.aws_vpc.vpc_a.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "mysubnet-a"
  }
}

# Recuperer Internet Gateway du membre 2
data "aws_internet_gateway" "gw_a" {
  filter {
    name   = "attachment.vpc-id"
    values = [data.aws_vpc.vpc_a.id]
  }

  filter {
    name   = "tag:Name"
    values = ["mygw-a"]
  }
}

# Recuperer la Route Table
data "aws_route_table" "rt_a" {
  filter {
    name   = "tag:Name"
    values = ["myrt-a"]
  }

  vpc_id = data.aws_vpc.vpc_a.id
}

# Associer le Subnet a la Route Table
resource "aws_route_table_association" "rt_associate_a" {
  subnet_id      = aws_subnet.subnet_a.id
  route_table_id = data.aws_route_table.rt_a.id
}

# Security Group
resource "aws_security_group" "sg_a" {
  name        = "allow_http_and_ssh"
  description = "Allow http and ssh inbound traffic"
  vpc_id      = data.aws_vpc.vpc_a.id

  tags = {
    Name = "allow-http-and-ssh"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ing1_http_a" {
  security_group_id = aws_security_group.sg_a.id
  cidr_ipv4         = data.aws_vpc.vpc_a.cidr_block
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "ing2_ssh_a" {
  security_group_id = aws_security_group.sg_a.id
  cidr_ipv4         = data.aws_vpc.vpc_a.cidr_block
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}