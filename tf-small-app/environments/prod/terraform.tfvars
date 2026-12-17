aws_region = "ap-southeast-1"
vpc_cidr = "10.20.0.0/16"
public_subnet_cidrs = ["10.20.0.0/24", "10.20.1.0/24"]
private_subnet_cidrs = ["10.20.10.0/24", "10.20.11.0/24"]
instance_type = "t3.small"
instance_count = 2
enable_nat_gateway = true
enable_ssm_endpoints = true
