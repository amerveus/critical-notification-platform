variable "project" {
  type    = string
  default = "critical-notification-platform"
}

variable "region" {
  type    = string
  default = "us-east-2"
}

variable "github_org" {
  type    = string
  default = "amerveus"
}

variable "github_repo" {
  type    = string
  default = "critical-notification-platform"
}

variable "github_org_id" {
  description = "Permanent numeric ID of the GitHub organization"
  type        = string
}

variable "github_repo_id" {
  description = "Permanent numeric ID of the GitHub repository"
  type        = string
}

variable "create_github_oidc_provider" {
  description = "false if this AWS account already has the GitHub provider"
  type        = bool
}

variable "alert_email" {
  description = "Where cost alerts are sent"
  type        = string
}

variable "monthly_budget_usd" {
  type    = number
  default = 50
}
