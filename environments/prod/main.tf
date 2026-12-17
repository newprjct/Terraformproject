terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "small-app"
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}

# Dev and prod call the SAME module. Only the values below differ.
module "webapp" {
  source = "../../modules/webapp"

  app_name    = var.app_name
  environment = "prod"

  vpc_cidr             = var.vpc_cidr
  az_count             = var.az_count
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs

  enable_nat_gateway       = var.enable_nat_gateway
  enable_ssm_vpc_endpoints = var.enable_ssm_vpc_endpoints

  instance_type        = var.instance_type
  instance_count       = var.instance_count
  root_volume_size_gb  = var.root_volume_size_gb
  bucket_force_destroy = var.bucket_force_destroy
}
