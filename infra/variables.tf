variable "aws_region" {
  type    = string
}

variable "cluster_name" {
  type    = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.32"
}

variable "allowed_api_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"] # Restrict to VPN/office CIDRs for production
}