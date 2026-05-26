output "accounts" {
  value = aws_organizations_organization.organization
}

output "data" {
  value = local.data
}

output "units" {
  value = local.units
}
