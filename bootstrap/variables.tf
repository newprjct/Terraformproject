variable "aws_region" {
  description = "Region for the state bucket and lock table."
  type        = string
  default     = "ap-southeast-1"
}

variable "state_bucket_prefix" {
  description = "Prefix for the state bucket. The account ID and region are appended to make it globally unique."
  type        = string
  default     = "synergy-tfstate"
}

variable "lock_table_name" {
  description = "Name of the DynamoDB lock table."
  type        = string
  default     = "synergy-tf-locks"
}

variable "github_repository" {
  description = "GitHub repository allowed to assume the roles, in the form ORG/REPO."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repository))
    error_message = "github_repository must look like ORG/REPO."
  }
}

variable "environments" {
  description = "Environments this AWS account hosts. Use [\"dev\"], [\"prod\"] or both."
  type        = set(string)
  default     = ["dev", "prod"]

  validation {
    condition     = alltrue([for e in var.environments : contains(["dev", "prod"], e)])
    error_message = "environments may only contain dev and prod."
  }
}

variable "create_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set false if this account already has one (there can be only one per account)."
  type        = bool
  default     = true
}

variable "deploy_policy_arns" {
  description = "Managed policies attached to the DEPLOY roles. AdministratorAccess is the simple default; replace it with a tighter policy once you know what you need."
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/AdministratorAccess"]
}
