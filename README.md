# tf-small-app

Small application on AWS built with Terraform: one reusable module (`webapp`), a `dev` and a `prod` environment, remote state with locking, and GitHub Actions CI using OIDC (no stored AWS keys).

> **Status: draft.** The code has not been run through `terraform fmt`, `validate` or `plan`. Do that first.

## What it builds

- VPC with 2 public and 2 private subnets across 2 AZs, internet gateway
- NAT gateway in **prod only** (single NAT)
- EC2 in private subnets (IMDSv2 only, encrypted gp3, SSM instance profile, no SSH)
- Security group: HTTP (80) from the VPC CIDR only
- S3 bucket: private, versioned, AES256, TLS-only, name includes app, environment and account ID

| | Dev | Prod |
|---|---|---|
| VPC CIDR | 10.10.0.0/16 | 10.20.0.0/16 |
| NAT | no | yes |
| EC2 | 1 x t3.micro | 2 x t3.small |
| State key | small-app/dev/terraform.tfstate | small-app/prod/terraform.tfstate |

## Layout

```
tf-small-app/
|-- modules/webapp/        reusable module (network, compute, storage)
|-- environments/dev/      dev settings + backend
|-- environments/prod/     prod settings + backend
|-- bootstrap/             one-time: state bucket, lock table, GitHub OIDC roles
|-- .github/workflows/     terraform.yml (plan, apply-dev, apply-prod)
`-- docs/
    |-- 01-INFRASTRUCTURE-REQUIREMENTS.md
    |-- 02-CHANGES-AND-DECISIONS.md
    `-- 03-BEGINNER-STEP-BY-STEP-GUIDE.md
```

## Quick start

1. Read `docs/03-BEGINNER-STEP-BY-STEP-GUIDE.md`.
2. `aws sso login --profile <PROFILE>`
3. Run `bootstrap/` once.
4. In `environments/dev`:
   ```
   cat > backend.hcl <<EOT
   bucket         = "<STATE_BUCKET_NAME>"
   dynamodb_table = "<LOCK_TABLE_NAME>"
   region         = "<AWS_REGION>"
   EOT
   terraform init -backend-config=backend.hcl
   terraform fmt -check -recursive ../../
   terraform validate
   terraform plan -out=tfplan
   terraform apply tfplan
   ```

## Credentials

No credentials live in this repository. Laptops use AWS SSO; GitHub Actions uses OIDC role assumption. Never commit access keys. If one leaks, deactivate and rotate it immediately and report it through the company incident process.

## Known limitations

See `docs/02-CHANGES-AND-DECISIONS.md`, especially: SSM does not work in dev without NAT or endpoints (O1), no web server is installed (O2), deploy roles default to AdministratorAccess (O4).
