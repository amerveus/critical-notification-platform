data "aws_iam_policy_document" "trust" {
  for_each = local.ci_roles

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity", "sts:TagSession"]

    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [each.value.subject]
    }
  }
}

resource "aws_iam_role" "ci" {
  for_each             = local.ci_roles
  name                 = "cnp-gha-${each.key}"
  assume_role_policy   = data.aws_iam_policy_document.trust[each.key].json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "ci" {
  for_each   = local.ci_roles
  role       = aws_iam_role.ci[each.key].name
  policy_arn = each.value.policy
}

# A plan takes the state lock, so it may write lock files and nothing else.
data "aws_iam_policy_document" "plan_lock" {
  statement {
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.tfstate.arn}/infra/*.tflock"]
  }
}

resource "aws_iam_role_policy" "plan_lock" {
  name   = "state-lock"
  role   = aws_iam_role.ci["plan"].id
  policy = data.aws_iam_policy_document.plan_lock.json
}

# Guardrail: staging cannot touch prod state (and the reverse), and
# no pipeline can rewrite the roles or state that control pipelines.
data "aws_iam_policy_document" "guardrail" {
  for_each = { apply-staging = "prod", apply-prod = "staging" }

  statement {
    sid     = "DenyOtherState"
    effect  = "Deny"
    actions = ["s3:*"]
    resources = [
      "${aws_s3_bucket.tfstate.arn}/infra/${each.value}/*",
      "${aws_s3_bucket.tfstate.arn}/bootstrap/*",
    ]
  }

  statement {
    sid    = "DenyChangingPipelineRoles"
    effect = "Deny"
    not_actions = [
      "iam:Get*",
      "iam:List*",
      "sts:*",
    ]
    resources = [for r in aws_iam_role.ci : r.arn]
  }
}

resource "aws_iam_role_policy" "guardrail" {
  for_each = data.aws_iam_policy_document.guardrail
  name     = "guardrail"
  role     = aws_iam_role.ci[each.key].id
  policy   = each.value.json
}
