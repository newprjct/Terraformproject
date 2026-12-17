output "vpc_id" { value = aws_vpc.this.id }
output "public_subnet_ids" { value = aws_subnet.public[*].id }
output "private_subnet_ids" { value = aws_subnet.private[*].id }
output "instance_ids" { value = aws_instance.app[*].id }
output "instance_private_ips" { value = aws_instance.app[*].private_ip }
output "app_bucket_name" { value = aws_s3_bucket.app.bucket }
output "ssm_vpc_endpoint_ids" { value = { for k, v in aws_vpc_endpoint.ssm : k => v.id } }
