# ---------------------------------------------------------------------------
# GitHub Actions -> AWS login using OIDC (no access keys stored anywhere).
#
# Per environment we create TWO roles:
#   small-app-<env>-deploy : used by the "apply" jobs  (GitHub Environment <env>)
#   small-app-<env>-plan   : used by the "plan" jobs   (GitHub Environment <env>-plan)
# The plan role is read-only (plus state access), so a pull request can never
# change infrastructure.
# ---------------------------------------------------------------------------

locals {
  github_oidc_url = "token.actions.githubusercontent.com"
}

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url            = "https://${local.github_oidc_url}"
  client_id_list = ["sts.amazonaws.com"]
  # AWS validates GitHub's certificate chain itself; this value is a required
  # placeholder on older provider versions.
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 0 : 1
  url   = "https://${local.github_oidc_url}"
}

locals {
  oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.github[0].arn
}

# --- Trust policies --------------------------------------------------------

data "aws_iam_policy_document" "trust_deploy" {
  for_each = var.environments

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.github_oidc_url}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.github_oidc_url}:sub"
      values   = ["repo:${var.github_repository}:environment:${each.key}"]
    }
  }
}

data "aws_iam_policy_document" "trust_plan" {
  for_each = var.environments

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.github_oidc_url}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.github_oidc_url}:sub"
      values   = ["repo:${var.github_repository}:environment:${each.key}-plan"]
    }
  }
}

# --- Deploy roles ----------------------------------------------------------

resource "aws_iam_role" "deploy" {
  for_each = var.environments

  name               = "small-app-${each.key}-deploy"
  assume_role_policy = data.aws_iam_policy_document.trust_deploy[each.key].json
}

resource "aws_iam_role_policy_attachment" "deploy" {
  for_each = {
    for pair in setproduct(tolist(var.environments), var.deploy_policy_arns) :
    "${pair[0]}|${pair[1]}" => { env = pair[0], arn = pair[1] }
  }

  role       = aws_iam_role.deploy[each.value.env].name
  policy_arn = each.value.arn
}

# --- Plan roles (read-only + state access) ---------------------------------

resource "aws_iam_role" "plan" {
  for_each = var.environments

  name               = "small-app-${each.key}-plan"
  assume_role_policy = data.aws_iam_policy_document.trust_plan[each.key].json
}

resource "aws_iam_role_policy_attachment" "plan_readonly" {
  for_each = var.environments

  role       = aws_iam_role.plan[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

data "aws_iam_policy_document" "state_access" {
  statement {
    sid       = "StateBucketList"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.state.arn]
  }

  statement {
    sid       = "StateObjectsReadWrite"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${aws_s3_bucket.state.arn}/small-app/*"]
  }

  statement {
    sid       = "StateLock"
    actions   = ["dynamodb:DescribeTable", "dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:DeleteItem"]
    resources = [aws_dynamodb_table.lock.arn]
  }
}

resource "aws_iam_policy" "state_access" {
  name   = "small-app-tf-state-access"
  policy = data.aws_iam_policy_document.state_access.json
}

resource "aws_iam_role_policy_attachment" "plan_state" {
  for_each = var.environments

  role       = aws_iam_role.plan[each.key].name
  policy_arn = aws_iam_policy.state_access.arn
}

# Deploy roles may be given a tighter policy than admin; they still need state access.
resource "aws_iam_role_policy_attachment" "deploy_state" {
  for_each = var.environments

  role       = aws_iam_role.deploy[each.key].name
  policy_arn = aws_iam_policy.state_access.arn
}
