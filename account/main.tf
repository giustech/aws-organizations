resource aws_organizations_account default {
  name      = var.name
  email     = var.email
  role_name = local.role_name
  iam_user_access_to_billing = "ALLOW"
  provider = aws.master
  parent_id = var.unit
  tags = {
    Name        = var.name
    Plataform   = var.name == "platform" ? "true" : "false"
    Provider    = "Terraform"
  }
}

module buckets {
  depends_on = [aws_organizations_account.default]
  source = "./module/buckets"
  for_each = local.buckets
  name                      = each.value.name
  noncurrent_days           = each.value.noncurrent_days
  newer_noncurrent_versions = each.value.newer_noncurrent_versions
  expiration_days           = each.value.expiration_days
  providers = {
    aws = aws.child
  }
}

# module "dns" {
#   depends_on = [aws_organizations_account.default]
#   source = "./module/dns"
#   for_each = local.domains
#   providers = {
#     aws = aws.child
#   }
#   domain_name = each.value
# }

# module "github_actions" {
#   source = "./module/github_actions"
#   account_number = aws_organizations_account.default.id
#   account_name = aws_organizations_account.default.name
#   buckets_arn = [
#     module.buckets["lambdas"].aws_s3_bucket.arn,
#     module.buckets["terraforms"].aws_s3_bucket.arn
#   ]
#   providers = {
#     aws = aws.child
#   }
# }

# module "fargate" {
#   depends_on   = [module.dns]
#   count        = length(var.vpc_id) > 0 ? 1 : 0
#   source       = "./module/fargate"
#   vpc_id       = var.vpc_id
#   cluster_name = "applications"
#   key_name     = var.ssh-key-pair
#   providers = {
#     aws = aws.child
#   }
# }
