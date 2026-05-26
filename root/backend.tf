terraform {
  backend "s3" {
    bucket = "giustech.root.terraform"
    key = "terraform.tfstate"
    region = "us-east-1"
  }
}
