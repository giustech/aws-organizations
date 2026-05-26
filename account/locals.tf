locals {
  role_name = "organization-account-access-role"
  domains = {
    for index, value in split("|", var.domains) : replace(value, ".", "_") => value
  }

  buckets = {
    lambdas = {
      name                      = "lambdas.${var.name}.tecmise.com"
      noncurrent_days           = 7
      newer_noncurrent_versions = 10
      expiration_days           = 0
    }
    terraforms = {
      name                      = "terraform.${var.name}.tecmise.com"
      noncurrent_days           = 0
      newer_noncurrent_versions = 0
      expiration_days           = 0
    }
  }


  preffix_certi_key = var.name != "production-s4s" ? replace(var.name, "-s4s", "_") : ""

}