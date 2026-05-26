provider "aws" {
  region = var.region
  alias = "master"
}

provider "aws" {
  alias  = "child"
  region = var.region
  assume_role {
    role_arn = "arn:aws:iam::${aws_organizations_account.default.id}:role/${aws_organizations_account.default.role_name}"
  }
}
