provider "aws" {
  region  = var.aws_region
  profile = "default"

  default_tags {
    tags = {
      Project     = "StatusPulse"
      Environment = "production"
      ManagedBy   = "Terraform"
      Owner       = "Zineb"
    }
  }
}
