provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.cluster_name
      ManagedBy = "Terraform"
    }
  }
}