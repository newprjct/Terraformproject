output "state_bucket_name" {
  description = "Put this in GitHub variable TF_STATE_BUCKET and in backend.hcl."
  value       = aws_s3_bucket.state.bucket
}

output "lock_table_name" {
  description = "Put this in GitHub variable TF_LOCK_TABLE and in backend.hcl."
  value       = aws_dynamodb_table.lock.name
}

output "aws_region" {
  description = "Put this in GitHub variable AWS_REGION."
  value       = var.aws_region
}

output "deploy_role_arns" {
  description = "GitHub variable AWS_ROLE_ARN for the GitHub Environments dev / prod."
  value       = { for k, r in aws_iam_role.deploy : k => r.arn }
}

output "plan_role_arns" {
  description = "GitHub variable AWS_ROLE_ARN for the GitHub Environments dev-plan / prod-plan."
  value       = { for k, r in aws_iam_role.plan : k => r.arn }
}
