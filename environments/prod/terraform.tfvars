# Values for the PROD environment. Nothing here is secret.

aws_region = "ap-southeast-1"
app_name   = "small-app"

vpc_cidr             = "10.20.0.0/16"
public_subnet_cidrs  = ["10.20.0.0/24", "10.20.1.0/24"]
private_subnet_cidrs = ["10.20.10.0/24", "10.20.11.0/24"]

# Prod: one NAT gateway so private instances can reach the internet
# (patches, package downloads) and SSM.
enable_nat_gateway       = true
enable_ssm_vpc_endpoints = false

instance_type  = "t3.small"
instance_count = 2

# Never let destroy wipe a prod bucket that still has data.
bucket_force_destroy = false
