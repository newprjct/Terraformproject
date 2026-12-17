variable "aws_region" {
  type = string
  default = "ap-southeast-1"
}
variable "vpc_cidr" {
  type = string
}
variable "public_subnet_cidrs" {
  type = list(string)
}
variable "private_subnet_cidrs" {
  type = list(string)
}
variable "instance_type" {
  type = string
}
variable "instance_count" {
  type = number
}
variable "enable_nat_gateway" {
  type = bool
}
variable "enable_ssm_endpoints" {
  type = bool
  default = true
}
