output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = aws_subnet.private[*].id
}

output "instance_ids" {
  description = "IDs of the EC2 instances."
  value       = aws_instance.app[*].id
}

output "bucket_name" {
  description = "Name of the S3 bucket."
  value       = aws_s3_bucket.app.bucket
}
