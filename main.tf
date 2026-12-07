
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
    key          = "Hela-wess/terraform.tfstate"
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



data "aws_vpc" "vpc_a" {
  filter {
    name   = "tag:Name"
    values = ["myvpc-a"]
  }
}


resource "aws_internet_gateway" "gw_a" {
  vpc_id = data.aws_vpc.vpc_a.id

  tags = {
    Name = "mygw-a"
  }
}


resource "aws_route_table" "rt_a" {
  vpc_id = data.aws_vpc.vpc_a.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw_a.id
  }

  tags = {
    Name = "myrt-a"
  }
}