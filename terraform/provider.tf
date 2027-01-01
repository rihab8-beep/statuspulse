provider "aws" {
  region  = var.aws_region
  profile = "ami"

  default_tags {
    tags = {
      Project     = "StatusPulse"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = "Safae"
    }
  }
}