resource aws_identitystore_group developers {
  identity_store_id = data.aws_ssoadmin_instances.sso_instances.identity_store_ids[0]
  display_name = "Developers"
  description  = "Grupo de desenvolvedores"
}

resource aws_identitystore_group administrators {
  identity_store_id = data.aws_ssoadmin_instances.sso_instances.identity_store_ids[0]
  display_name      = "Administrators"
  description       = "Grupo de administradores"
}

resource aws_identitystore_group billing {
  identity_store_id = data.aws_ssoadmin_instances.sso_instances.identity_store_ids[0]
  display_name      = "Billing"
  description       = "Grupo de billing"
}
