resource aws_identitystore_user users {
  for_each = {
    for user in var.users : user.username => user
  }

  name {
    family_name = each.value.family_name # Sobrenome
    given_name  = each.value.given_name  # Primeiro nome
  }

  identity_store_id = data.aws_ssoadmin_instances.sso_instances.identity_store_ids[0]
  display_name = "${each.value.given_name} ${each.value.family_name}"
  user_name = each.value.username

  emails {
    primary = true             # Marca como e-mail principal do usuário.
    value   = each.value.email
  }
}

resource aws_identitystore_group_membership administrators {
  count             = length(local.admin_users)
  group_id          = aws_identitystore_group.administrators.group_id
  identity_store_id = data.aws_ssoadmin_instances.sso_instances.identity_store_ids[0]
  member_id = local.admin_users[count.index]["user_id"]
}

resource aws_identitystore_group_membership developers {
  count             = length(local.developers_users)
  group_id          = aws_identitystore_group.developers.group_id
  identity_store_id = data.aws_ssoadmin_instances.sso_instances.identity_store_ids[0]
  member_id         = local.developers_users[count.index]["user_id"]
}

resource aws_identitystore_group_membership billing {
  count             = length(local.billing_users)
  group_id          = aws_identitystore_group.billing.group_id
  identity_store_id = data.aws_ssoadmin_instances.sso_instances.identity_store_ids[0]
  member_id         = local.billing_users[count.index]["user_id"]
}


resource aws_ssoadmin_permission_set administrators {
  instance_arn = data.aws_ssoadmin_instances.sso_instances.arns[0]
  name         = "AdministratorsPermissions"
  description  = "Permissões de adminiistração"
  session_duration = "PT8H"
}

resource aws_ssoadmin_permission_set billing {
  instance_arn     = data.aws_ssoadmin_instances.sso_instances.arns[0]
  name             = "BillingPermissions"
  description      = "Permissões de billing"
  session_duration = "PT8H"
}

resource aws_ssoadmin_permission_set developers {
  instance_arn     = data.aws_ssoadmin_instances.sso_instances.arns[0]
  name             = "DevelopersPermissions"
  description      = "Permissões de desenvolvedor"
  session_duration = "PT8H"
}


resource aws_ssoadmin_permission_set_inline_policy administrators {
  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "*"  # Todas as ações em todos os serviços.
        Resource = "*"  # Sobre qualquer recurso.
      }
    ]
  })
  instance_arn       = data.aws_ssoadmin_instances.sso_instances.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrators.arn
}

resource aws_ssoadmin_permission_set_inline_policy developers {
  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "apigateway:GET",
          "apigateway:HEAD",
          "apigateway:OPTIONS",
          "apigateway:PATCH",
          "apigateway:POST",
          "apigateway:PUT",
          "apigateway:DELETE",
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        Action = ["s3:*"]
        Effect = "Allow"
        Resource = [
          "arn:aws:s3:::tecmise-temp-bucket-dump-prod",
          "arn:aws:s3:::tecmise-temp-bucket-dump-prod/*",
        ]
      },
      {
        Action = [
          "autoscaling:Describe*",
          "cloudformation:Describe*",
          "cloudformation:EstimateTemplateCost",
          "cloudformation:Get*",
          "cloudformation:List*",
          "cloudformation:ValidateTemplate",
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:LookupEvents",
          "cloudwatch:Describe*",
          "cloudwatch:Get*",
          "cloudwatch:List*",
          "dynamodb:BatchGetItem",
          "dynamodb:Describe*",
          "dynamodb:GetItem",
          "dynamodb:List*",
          "dynamodb:Query",
          "dynamodb:Scan",
          "ec2:Describe*",
          "ec2:GetConsoleOutput",
          "ecr:BatchGetImage",
          "ecr:Describe*",
          "ecr:GetAuthorizationToken",
          "ecr:GetDownloadUrlForLayer",
          "ecr:GetLifecyclePolicy",
          "ecr:GetLifecyclePolicyPreview",
          "ecr:GetRepositoryPolicy",
          "ecr:List*",
          "ecs:Describe*",
          "ecs:List*",
          "elasticloadbalancing:Describe*",
          "iam:Generate*",
          "iam:Get*",
          "iam:List*",
          "kms:Describe*",
          "kms:Get*",
          "kms:List*",
          "lambda:Get*",
          "lambda:List*",
          "lambda:InvokeFunction",
          "logs:Describe*",
          "logs:Get*",
          "logs:FilterLogEvents",
          "logs:TestMetricFilter",
          "rds:Describe*",
          "rds:ListTagsForResource",
          "route53:Get*",
          "route53:List*",
          "s3:Get*",
          "s3:List*",
          "sns:Get*",
          "sns:List*",
          "sqs:Get*",
          "sqs:List*",
          "cloudfront:Get*",
          "cloudfront:List*",
          "cloudfront:Describe*",
          "cloudfront:CreateInvalidation",
          "ssm:Get*",
          "ssm:List*",
          "ssm:Describe*",
          "sqs:SendMessage",
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:ListQueues",
          "sns:Publish",
          "sns:Subscribe",
          "sns:ListSubscriptionsByTopic",
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
  instance_arn       = data.aws_ssoadmin_instances.sso_instances.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.developers.arn
}

# Política do billing: acesso somente-leitura a custos, orçamentos e faturamento.
resource aws_ssoadmin_permission_set_inline_policy billing {
  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          # aws-portal: console antigo de billing (ainda necessário para algumas visualizações).
          "aws-portal:ViewBilling",
          "aws-portal:ViewUsage",
          "aws-portal:ViewAccount",
          "aws-portal:ViewPaymentMethods",
          # budgets: leitura de orçamentos e alertas de custo configurados.
          "budgets:ViewBudget",
          "budgets:DescribeBudgetAction",
          "budgets:DescribeBudgetActionsForAccount",
          "budgets:DescribeBudgetActionsForBudget",
          # ce (Cost Explorer): análise detalhada de custos, previsões e recomendações de economia.
          "ce:GetCostAndUsage",
          "ce:GetCostForecast",
          "ce:GetDimensionValues",
          "ce:GetReservationUtilization",
          "ce:GetReservationCoverage",
          "ce:GetReservationPurchaseRecommendation",
          "ce:GetSavingsPlansCoverage",
          "ce:GetSavingsPlansPurchaseRecommendation",
          "ce:GetSavingsPlansUtilization",
          "ce:GetSavingsPlansUtilizationDetails",
          "ce:GetTags",
          "ce:GetUsageForecast",
          # cur: acesso às definições de relatórios de uso e custo (Cost and Usage Reports).
          "cur:DescribeReportDefinitions"
        ]
        Resource = "*"
      }
    ]
  })
  instance_arn       = data.aws_ssoadmin_instances.sso_instances.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.billing.arn
}


# ─── ATRIBUIÇÕES DE ACESSO (ACCOUNT ASSIGNMENTS) ─────────────────────────────
# Vincula um grupo + permission set a cada conta AWS da Organization.
# O resultado é: "o grupo X pode acessar a conta Y com as permissões Z".
# A conta 418799573409 é a conta master/root — excluída para evitar acesso direto.

# Atribui o permission set de administradores a todas as contas (exceto a master).
resource aws_ssoadmin_account_assignment administrators {
  for_each = {
    for index, account in aws_organizations_organization.organization.accounts :
    account.id => account
    if (account.id != "418799573409" && account.status == "ACTIVE")
  }
  instance_arn       = data.aws_ssoadmin_instances.sso_instances.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrators.arn
  # O principal é um GRUPO (não um usuário individual).
  principal_type = "GROUP"
  principal_id   = aws_identitystore_group.administrators.group_id
  # O alvo é uma conta AWS específica da Organization.
  target_type = "AWS_ACCOUNT"
  target_id   = each.value.id
}

# Atribui o permission set de desenvolvedores a todas as contas ativas (exceto a master).
resource aws_ssoadmin_account_assignment developers {
  for_each = {
    for index, account in aws_organizations_organization.organization.accounts :
    account.id => account
    if (account.id != "418799573409" && account.status == "ACTIVE")
  }
  instance_arn       = data.aws_ssoadmin_instances.sso_instances.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.developers.arn
  principal_type     = "GROUP"
  principal_id       = aws_identitystore_group.developers.group_id
  target_type        = "AWS_ACCOUNT"
  target_id          = each.value.id
}

# Atribui o permission set de billing a todas as contas ativas (exceto a master).
resource aws_ssoadmin_account_assignment billing {
  for_each = {
    for index, account in aws_organizations_organization.organization.accounts :
    account.id => account
    if (account.id != "418799573409" && account.status == "ACTIVE")
  }
  instance_arn       = data.aws_ssoadmin_instances.sso_instances.arns[0]
  permission_set_arn = aws_ssoadmin_permission_set.billing.arn
  principal_type     = "GROUP"
  principal_id       = aws_identitystore_group.billing.group_id
  target_type        = "AWS_ACCOUNT"
  target_id          = each.value.id
}
