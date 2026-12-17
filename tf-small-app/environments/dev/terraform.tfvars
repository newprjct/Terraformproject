aws_region = "ap-southeast-1"
vpc_cidr = "10.10.0.0/16"
public_subnet_cidrs = ["10.10.0.0/24", "10.10.1.0/24"]
private_subnet_cidrs = ["10.10.10.0/24", "10.10.11.0/24"]
instance_type = "t3.micro"
instance_count = 1
enable_nat_gateway = false
enable_ssm_endpoints = true
