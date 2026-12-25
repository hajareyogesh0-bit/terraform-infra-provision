terraform {
  backend "s3" {
    bucket       = "aapla-bazar-tfstate-bucket"
    key          = "eks/prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
