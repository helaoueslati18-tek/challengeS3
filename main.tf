
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
   backend "s3" {
    bucket       = "terraform-state-hela"
     key          = "terraform.tfstate"
     region       = "us-east-1"
     encrypt      = true
     use_lockfile = true
   }
}

provider "aws" {
  region  = "us-east-1"
  profile = "terraform-lab"
}

# S3 bucket pour Terraform State
resource "aws_s3_bucket" "tfstate" {
  bucket        = "terraform-state-hela"
  force_destroy = true

  tags = {
    Name = "tfstate-hela"
  }
}

# Activer le versioning
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Bloquer l'acces public
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# VPC par defaut
data "aws_vpc" "default" {
  default = true
}

# Image Ubuntu 22.04
data "aws_ami" "ubuntu_c" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Subnet dans us-east-1a
resource "aws_subnet" "subnet_c" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "172.31.100.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "mysubnet-c"
  }
}

# Instance EC2
resource "aws_instance" "ec2_c" {
  ami           = data.aws_ami.ubuntu_c.id
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.subnet_c.id

  tags = {
    Name = "myec2-c"
  }
}
