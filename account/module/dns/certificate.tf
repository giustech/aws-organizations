# resource aws_acm_certificate default {
#     depends_on = [ aws_route53_zone.default ]
#     domain_name = "*.${var.domain_name}"
#     validation_method = "DNS"
#     lifecycle {
#         create_before_destroy = true
#     }
# }