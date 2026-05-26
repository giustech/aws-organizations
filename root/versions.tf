# Define a versão exata do provider AWS exigida por esta stack.
# Fixar a versão (5.81.0) evita que um "terraform init" em nova máquina
# baixe uma versão mais nova que possa ter breaking changes.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.81.0"
    }
  }
}
