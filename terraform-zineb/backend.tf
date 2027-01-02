terraform {
  backend "s3" {
    bucket       = "statuspulse-tfstate-969567512982-eu-west-3"
    key          = "zineb/terraform.tfstate"
    region       = "eu-west-3"
    profile      = "default"
    use_lockfile = true
  }
}
