output "state_bucket" {
  value = aws_s3_bucket.tfstate.bucket
}

output "ci_role_arns" {
  value = { for name, role in aws_iam_role.ci : name => role.arn }
}

output "trusted_subjects" {
  value = { for name, role in local.ci_roles : name => role.subject }
}
