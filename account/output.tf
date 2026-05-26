# output "organization" {
#   value = aws_organizations_account.default.parent_id
# }
#
# output "buckets" {
#   value = module.buckets
# }
#
# output "domains" {
#   value = local.domains
# }

# output reoute_zone {
#   value = {
#     tecmise_com = aws_route53_zone.tecmise_com.zone_id
#     tecmise_net = aws_route53_zone.tecmise_net.zone_id
#     safe4school = aws_route53_zone.safe4school.zone_id
#   }
# }



output "account_name" {
  value = aws_organizations_account.default.name
}
