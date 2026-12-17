variable "app_name" {
  type = string
  default = "small-app"
}
variable "environment" {
  type = string
  validation {
    condition = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be dev or prod."
  }
}
variable "vpc_cidr" { type = string
  validation {
    condition = can(cidrnetmask(var.vpc_cidr))
    error_message = "Enter a valid IPv4 CIDR."
  }
}
variable "public_subnet_cidrs" { type = list(string)
  validation {
    condition = length(var.public_subnet_cidrs) == 2 && alltrue([for c in var.public_subnet_cidrs : can(cidrnetmask(c))])
    error_message = "Exactly two valid public IPv4 CIDRs required."
  }
}
variable "private_subnet_cidrs" { type = list(string)
  validation {
    condition = length(var.private_subnet_cidrs) == 2 && alltrue([for c in var.private_subnet_cidrs : can(cidrnetmask(c))])
    error_message = "Exactly two valid private IPv4 CIDRs required."
  }
}
variable "instance_type" {
  type = string
}
variable "instance_count" { type = number
  validation {
    condition = var.instance_count >= 1 && var.instance_count <= 2 && floor(var.instance_count) == var.instance_count
    error_message = "Instance count must be 1 or 2."
  }
}
variable "enable_nat_gateway" {
  type = bool
  default = false
}
variable "enable_ssm_endpoints" {
  type = bool
  default = true
}
