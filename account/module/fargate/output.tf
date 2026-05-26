output "aws_vpc" {
  value = data.aws_vpc.vpc
}

output "subnets" {
  value = data.aws_subnets.subnets
}

output "subnets_private" {
  value = data.aws_subnets.subnets_private
}
