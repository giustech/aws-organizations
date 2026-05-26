
variable "users" {
  type = list(object({
    username    = string # Login no portal SSO (ex: "joao.silva")
    email       = string # E-mail para receber o convite de ativação da conta SSO
    role        = string # Grupo de permissão: Administrators | Developers | Billing
    family_name = string # Sobrenome (usado no campo name.family_name do Identity Store)
    given_name  = string # Primeiro nome (usado no campo name.given_name do Identity Store)
  }))
}
