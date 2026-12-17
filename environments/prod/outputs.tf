output "vpc_id" {
  description = "VPC ID."
  value       = module.webapp.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.webapp.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = module.webapp.private_subnet_ids
}

output "instance_ids" {
  description = "EC2 instance IDs."
  value       = module.webapp.instance_ids
}

output "bucket_name" {
  description = "S3 bucket name."
  value       = module.webapp.bucket_name
}
