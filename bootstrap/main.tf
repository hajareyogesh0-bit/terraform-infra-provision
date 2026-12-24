terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      ManagedBy = "Terraform-Bootstrap"
    }
  }
}

# 1. S3 bucket for Terraform state + native locking (use_lockfile = true)
resource "aws_s3_bucket" "tf_state" {
  bucket        = var.state_bucket_name
  force_destroy = false
}

resource "aws_s3_bucket_versioning" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 2. GitHub OIDC provider
resource "aws_iam_openid_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# 3. CI/CD IAM role trusted by your GitHub repo/branch
data "aws_iam_policy_document" "github_oidc_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:${var.github_branch_ref}"]
    }
  }
}

resource "aws_iam_role" "cicd_eks" {
  name               = var.cicd_role_name
  assume_role_policy = data.aws_iam_policy_document.github_oidc_assume.json
}

# 4. Permissions for Terraform state + VPC/EKS/IAM/EC2 provisioning
data "aws_iam_policy_document" "cicd_eks_permissions" {
  statement {
    sid    = "TerraformStateBucketAccess"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      aws_s3_bucket.tf_state.arn,
      "${aws_s3_bucket.tf_state.arn}/*"
    ]
  }

  statement {
    sid    = "EksAndNetworkingProvisioning"
    effect = "Allow"
    actions = [
      "eks:*",
      "ec2:*",
      "iam:*",
      "kms:*",
      "logs:*"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "cicd_eks_inline" {
  name   = "${var.cicd_role_name}-policy"
  role   = aws_iam_role.cicd_eks.id
  policy = data.aws_iam_policy_document.cicd_eks_permissions.json
}

output "state_bucket_name" {
  value = aws_s3_bucket.tf_state.bucket
}

output "cicd_role_arn" {
  value = aws_iam_role.cicd_eks.arn
}