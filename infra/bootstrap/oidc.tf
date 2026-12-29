resource "aws_iam_openid_connect_provider" "github" {
  count          = var.create_github_oidc_provider ? 1 : 0
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.create_github_oidc_provider ? 0 : 1
  url   = "https://token.actions.githubusercontent.com"
}

locals {
  oidc_arn = (var.create_github_oidc_provider
    ? aws_iam_openid_connect_provider.github[0].arn
  : data.aws_iam_openid_connect_provider.github[0].arn)

  # New repositories put permanent numeric IDs in the token:
  # repo:ORG@ORG_ID/REPO@REPO_ID:environment:staging
  repo_subject = join("", [
    "repo:${var.github_org}@${var.github_org_id}",
    "/${var.github_repo}@${var.github_repo_id}",
  ])

  # role name => (which job may use it, what it may do)
  ci_roles = {
    plan = {
      subject = "${local.repo_subject}:pull_request"
      policy  = "arn:aws:iam::aws:policy/ReadOnlyAccess"
    }
    apply-staging = {
      subject = "${local.repo_subject}:environment:staging"
      policy  = "arn:aws:iam::aws:policy/AdministratorAccess"
    }
    apply-prod = {
      subject = "${local.repo_subject}:environment:prod"
      policy  = "arn:aws:iam::aws:policy/AdministratorAccess"
    }
  }
}
