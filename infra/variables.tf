variable "aws_region" {
  type        = string
  description = "AWS region for the S3 backend, VPC, and EKS cluster"
}

variable "cluster_name" {
  type        = string
  description = "Name of the EKS cluster"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for private subnets (one per AZ)"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for public subnets (one per AZ)"
}
variable "eks_admin_principal_arns" {
  type        = list(string)
  description = "IAM role or user ARNs granted EKS ClusterAdmin access"
  default     = []
}
