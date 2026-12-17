# Remote state: S3 bucket + DynamoDB table for locking.
#
# Backend blocks cannot use variables, so the environment-specific part (the
# key) is written here, and the account-specific parts (bucket, lock table,
# region) are supplied at init time:
#
#   terraform init -backend-config=backend.hcl
#
# See docs/03-BEGINNER-STEP-BY-STEP-GUIDE.md for how to create backend.hcl.
terraform {
  backend "s3" {
    key     = "small-app/prod/terraform.tfstate"
    encrypt = true
  }
}
