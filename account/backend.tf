terraform {
  backend "s3" {
    bucket = "giustech.root.terraform"
    key    = "labs/terraform.tfstate"
    region = "us-east-1"
  }
}
