provider "aws" { region = var.aws_region }
module "webapp" {
  source = "../../modules/webapp"
  app_name = "small-app"
  environment = "prod"
  vpc_cidr = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  instance_type = var.instance_type
  instance_count = var.instance_count
  enable_nat_gateway = var.enable_nat_gateway
  enable_ssm_endpoints = var.enable_ssm_endpoints
}
