# Values for the DEV environment. Nothing here is secret.

aws_region = "ap-southeast-1"
app_name   = "small-app"

vpc_cidr             = "10.10.0.0/16"
public_subnet_cidrs  = ["10.10.0.0/24", "10.10.1.0/24"]
private_subnet_cidrs = ["10.10.10.0/24", "10.10.11.0/24"]

# Dev saves money: no NAT gateway.
enable_nat_gateway = false

# Without NAT, Session Manager cannot reach the instances unless you add the
# SSM VPC endpoints. Set to true if you need to log in to dev instances
# (adds ~3 interface endpoints x 2 AZs of hourly cost).
enable_ssm_vpc_endpoints = false

instance_type  = "t3.micro"
instance_count = 1

# Dev bucket can be deleted by "terraform destroy" even if it has files.
bucket_force_destroy = true
