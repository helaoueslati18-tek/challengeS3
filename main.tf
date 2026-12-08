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
    key          = "youssef/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "terraform-lab"
}
data "aws_vpc" "vpc_a" {
  filter {
    name   = "tag:Name"
    values = ["myvpc-a"]
  }
}

data "aws_subnet" "subnet_a" {
  filter {
    name   = "tag:Name"
    values = ["mysubnet-a"]
  }

  vpc_id = data.aws_vpc.vpc_a.id
}


data "aws_security_group" "sg_a" {
  filter {
    name   = "tag:Name"
    values = ["allow-http-and-ssh"]
  }

  vpc_id = data.aws_vpc.vpc_a.id
}

data "aws_ami" "ubuntu_a" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
resource "aws_instance" "ec2_a" {
  ami                    = data.aws_ami.ubuntu_a.id
  subnet_id              = data.aws_subnet.subnet_a.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [data.aws_security_group.sg_a.id]

  tags = {
    Name = "myec2-membre4"
  }
}