variable "aws_region" {
  type        = string
  description = "AWS region for the Terraform state bucket and EKS cluster"
  default     = "ap-south-1"
}

variable "state_bucket_name" {
  type        = string
  description = "Globally unique S3 bucket name for Terraform state"
}

variable "github_repo" {
  type        = string
  description = "GitHub repository in owner/repo format"
}

variable "github_branch_ref" {
  type        = string
  description = "Git ref allowed to assume the CI/CD role"
  default     = "refs/heads/main"
}

variable "cicd_role_name" {
  type        = string
  description = "IAM role name assumed by GitHub Actions via OIDC"
  default     = "github-actions-terraform-eks"
}