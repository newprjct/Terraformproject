variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-southeast-1"
}

variable "app_name" {
  description = "Application name used in resource names."
  type        = string
  default     = "small-app"
}

variable "vpc_cidr" {
  description = "VPC CIDR block."
  type        = string
}

variable "az_count" {
  description = "Number of Availability Zones."
  type        = number
  default     = 2
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs, one per AZ."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs, one per AZ."
  type        = list(string)
}

variable "enable_nat_gateway" {
  description = "Create a NAT gateway. false in dev."
  type        = bool
  default     = false
}

variable "enable_ssm_vpc_endpoints" {
  description = "Create SSM VPC endpoints (lets you use Session Manager when there is no NAT)."
  type        = bool
  default     = false
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "instance_count" {
  description = "Number of EC2 instances."
  type        = number
}

variable "root_volume_size_gb" {
  description = "Root volume size in GB."
  type        = number
  default     = 20
}

variable "bucket_force_destroy" {
  description = "Allow destroy to delete a non-empty bucket."
  type        = bool
  default     = false
}
