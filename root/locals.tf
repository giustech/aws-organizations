locals {
  data = yamldecode(file("${path.module}/../accounts.yaml"))
  units = local.data["units"] != null ? distinct(local.data["units"]) : []
  admin_users = flatten([
    for value in var.users : aws_identitystore_user.users[value.username] if value.role == "Administrators"
  ])

  developers_users = flatten([
    for value in var.users : aws_identitystore_user.users[value.username] if value.role == "Developers"
  ])

  billing_users = flatten([
    for value in var.users : aws_identitystore_user.users[value.username] if value.role == "Billing"
  ])
}
