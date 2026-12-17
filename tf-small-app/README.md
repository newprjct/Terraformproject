# Terraform Small App on AWS

A runnable Terraform project based on the supplied Synergy Terraform Small App Guide. It deploys a deliberately **private**, lightweight Python HTTP demo on Amazon Linux 2023 EC2. This is infrastructure plus a demo app, not an internet-facing production website.

## Architecture and comparison

| Resource | dev | prod |
|---|---|---|
| VPC | 10.10.0.0/16 | 10.20.0.0/16 |
| Public subnets | 2, in 2 AZs | 2, in 2 AZs |
| Private subnets | 2, in 2 AZs | 2, in 2 AZs |
| EC2 | 1 x t3.micro | 2 x t3.small |
| NAT | none | 1 (single-AZ failure risk) |
| VPC SSM interface endpoints | 3 services, 2 AZs | 3 services, 2 AZs |
| Data bucket | blocked public access, AES256, versioning, TLS-only | same |
| State key | small-app/dev/terraform.tfstate | small-app/prod/terraform.tfstate |

EC2 exposes port 80 **only within the VPC**, never public IP or SSH. The demo listens on port 80 and is installed via user data (no package downloads). SSM access uses private interface endpoints, including in dev with no NAT. There is **no ALB, Route53, application-level TLS, ASG, database, or public website**.

## First-time setup

Prerequisites: Terraform >= 1.10, AWS CLI, an authorized AWS login (prefer IAM Identity Center / short-lived credentials); AWS account with appropriate IAM permissions. Terraform AWS provider is constrained to 5.x per the original guide. Select a region with 2 AZs, supported instance types and Systems Manager endpoint services.

1. Create an **independent S3 state bucket** in each target AWS account/region *before running Terraform*, with versioning, server-side encryption, all four public-access blocks, TLS-only bucket policy and least-privilege backend access. Do not store application data in the state bucket. Terraform >=1.10 uses native S3 lockfiles; **DynamoDB locking from the source guide is deprecated**. No backend credentials go in the repository.
2. Authenticate securely, e.g. `aws sso login --profile PROFILE` then `export AWS_PROFILE=PROFILE`.
3. From project root run:

```sh
cd environments/dev
terraform init -backend-config="bucket=YOUR_EXISTING_STATE_BUCKET" -backend-config="region=ap-southeast-1"
terraform fmt -check -recursive ../..
terraform validate
terraform plan -out=tfplan
# Review costs, IAM permissions, security and changes before applying:
terraform apply tfplan
terraform output
```

For prod, repeat from `environments/prod` using the production account/profile and backend bucket. The `terraform.tfvars` file is an editable non-secret example. Data bucket names include `small-app`, environment, account ID, and region: check for global-name collisions. A bucket with retained objects or versions cannot be destroyed automatically (`force_destroy=false`).

## Checking the app

After apply, use Systems Manager Session Manager to connect to an EC2 instance (IAM authorization and SSM agent connectivity required). Run `curl http://localhost/` on the instance; or connect to the **private IP** from approved VPC-connected clients. Without VPN or a bastion there is no external HTTP access. The service is a basic Python HTTP server suitable for a lab only.

## GitHub Actions deployment

Workflow `.github/workflows/terraform.yml` validates/plans both environments on PRs; on pushes to `main`, it re-plans/applies dev and then prod. It uses AWS OIDC credentials, no static keys. **No plan artifact is published:** Terraform plan files can carry sensitive state; the apply jobs re-plan under their own trusted environments instead. `prod` must be configured with GitHub environment required reviewers, branch restrictions and a protected `main` branch. CI pipeline YAML alone does not enforce reviewer approval.

Create GitHub environments `dev-plan`, `prod-plan`, `dev`, `prod`, each with environment variables `AWS_ROLE_ARN`, `AWS_REGION`, `TF_STATE_BUCKET`. Create matching AWS IAM OIDC principals and roles; restrict trust to your actual repository and precise environment subject (`repo:ORG/REPO:environment:ENV`) plus audience `sts.amazonaws.com`. Distinct plan roles should have **read-only infrastructure permissions**, with backend lockfile permissions to plan; apply roles are scoped to their environment. **Important**: untrusted pull requests must not receive powerful AWS roles; configure CI permissions, fork-PR policy and GitHub environment protection before enabling this workflow. Many enterprises should run PR validation without cloud access and plan only trusted branches instead.

Example trust condition to adapt to the actual OIDC token format (for modern GitHub repos immutable-subject claim formats may differ):

```json
{"StringEquals":{"token.actions.githubusercontent.com:aud":"sts.amazonaws.com","token.actions.githubusercontent.com:sub":"repo:ORG/REPO:environment:prod"}}
```

## Analysis and caveats

- The original PDF estimates ~25 dev / ~28 prod Terraform resources but does not show validated code. This project **adds six interface-endpoint ENIs across two AZs in each environment**, so counts and costs differ. Always use the actual `terraform plan` rather than those estimates.
- **Cost**: EC2, NAT gateway, elastic IPv4, interface endpoints, data transfer and S3 are billable. Interface endpoint costs are intentionally accepted to make private dev SSM workable without NAT. Check your regional pricing.
- **Availability**: prod uses one NAT in one AZ; if that AZ fails, other-AZ instances lose outbound NAT. Production-grade architecture should evaluate NAT per AZ, an ALB plus health checks, ASG and monitoring.
- **Security**: SSM instance profile, IMDSv2, encrypted gp3 roots, restricted HTTP ingress, no SSH, blocked public S3 ACLs/policy, bucket TLS-only policy. Egress is currently unrestricted at SG level and should be tightened after defining required destinations. Production should add CloudWatch logs/alarms, patching, security scanning, least-privilege IAM and OIDC policy review.
- **App**: no authentication or TLS; use only as an internal smoke-test web server. `user_data` is not an application deployment pipeline.
- **Validation**: no AWS account access, backend credentials, `terraform init/validate/plan` or real deployment was performed here; inspect and run in your environment.

## References
- Source: `Synergy Terraform Small App Guide.pdf` supplied by user (not redistributed).
- https://developer.hashicorp.com/terraform/language/backend/s3
- https://docs.aws.amazon.com/systems-manager/latest/userguide/setup-create-vpc.html
- https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws
