resource "aws_organizations_organizational_unit" "units" {
  for_each = toset(local.units)
  name = each.value
  parent_id = aws_organizations_organization.organization.roots[0].id
  tags = {
    Name     = each.value
    Provider = "Terraform"
  }
}
