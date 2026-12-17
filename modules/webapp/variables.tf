variable "app_name" {
  description = "Short application name. Used in resource names and the S3 bucket name."
  type        = string
  default     = "small-app"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,30}[a-z0-9]$", var.app_name))
    error_message = "app_name must be 3-32 characters: lowercase letters, digits and hyphens, not starting or ending with a hyphen."
  }
}

variable "environment" {
  description = "Environment name. Must be dev or prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be either \"dev\" or \"prod\"."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC, for example 10.10.0.0/16."
  type        = string

  validation {
    # cidrnetmask() fails on an invalid CIDR, so can() turns that into false.
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block, for example 10.10.0.0/16."
  }
}

variable "az_count" {
  description = "How many Availability Zones to use. The design uses 2."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "public_subnet_cidrs" {
  description = "One CIDR per AZ for the public subnets. The list length must equal az_count."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) >= 2 && alltrue([for c in var.public_subnet_cidrs : can(cidrnetmask(c))])
    error_message = "public_subnet_cidrs needs at least 2 entries and every entry must be a valid CIDR."
  }
}

variable "private_subnet_cidrs" {
  description = "One CIDR per AZ for the private subnets. The list length must equal az_count."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) >= 2 && alltrue([for c in var.private_subnet_cidrs : can(cidrnetmask(c))])
    error_message = "private_subnet_cidrs needs at least 2 entries and every entry must be a valid CIDR."
  }
}

variable "enable_nat_gateway" {
  description = "Create one NAT gateway (single NAT) for outbound internet from private subnets. true for prod, false for dev."
  type        = bool
  default     = false
}

variable "enable_ssm_vpc_endpoints" {
  description = "Create VPC interface endpoints for SSM so instances are reachable through Session Manager without a NAT gateway. Costs extra; leave false unless dev needs SSM."
  type        = bool
  default     = false
}

variable "instance_type" {
  description = "EC2 instance type, for example t3.micro."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]*\\.[a-z0-9]+$", var.instance_type))
    error_message = "instance_type must look like t3.micro."
  }
}

variable "instance_count" {
  description = "Number of EC2 instances. They are spread across the private subnets."
  type        = number

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 10 && floor(var.instance_count) == var.instance_count
    error_message = "instance_count must be a whole number from 1 to 10."
  }
}

variable "root_volume_size_gb" {
  description = "Root EBS volume size in GB (gp3, encrypted)."
  type        = number
  default     = 20

  validation {
    condition     = var.root_volume_size_gb >= 8 && var.root_volume_size_gb <= 500
    error_message = "root_volume_size_gb must be between 8 and 500."
  }
}

variable "bucket_force_destroy" {
  description = "Allow terraform destroy to delete the S3 bucket even if it contains objects. Keep false in prod."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags added to every resource."
  type        = map(string)
  default     = {}
}
