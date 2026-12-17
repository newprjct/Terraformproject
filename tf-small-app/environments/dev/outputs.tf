output "vpc_id" { value = module.webapp.vpc_id }
output "public_subnet_ids" { value = module.webapp.public_subnet_ids }
output "private_subnet_ids" { value = module.webapp.private_subnet_ids }
output "instance_ids" { value = module.webapp.instance_ids }
output "instance_private_ips" { value = module.webapp.instance_private_ips }
output "app_bucket_name" { value = module.webapp.app_bucket_name }
output "ssm_vpc_endpoint_ids" { value = module.webapp.ssm_vpc_endpoint_ids }
