.PHONY: check-root install-root check-account install-account verify-credentials generate-tf-vars

# Load AWS credentials from .env file
define load_env
    $(if $(wildcard .env),\
        $(eval include .env)\
        $(eval export $(shell sed -e '/^\#/d' -e 's/\r$$//' -e 's/=.*//' .env))\
    )
endef

verify-credentials:
	$(call load_env)
	@echo "-----------------------------------------------------"
	@echo "Verificando credenciais AWS..."
	@echo "-----------------------------------------------------"
	@if [ -z "$$AWS_ACCESS_KEY_ID" ]; then echo "ERRO: AWS_ACCESS_KEY_ID não está definida."; exit 1; fi
	@if [ -z "$$AWS_SECRET_ACCESS_KEY" ]; then echo "ERRO: AWS_SECRET_ACCESS_KEY não está definida."; exit 1; fi
	@if [ -z "$$AWS_DEFAULT_REGION" ]; then echo "ERRO: AWS_DEFAULT_REGION não está definida."; exit 1; fi
	@echo "AWS_ACCESS_KEY_ID está definida."
	@echo "AWS_SECRET_ACCESS_KEY está definida."
	@echo "AWS_DEFAULT_REGION está definida: $$AWS_DEFAULT_REGION."
	@echo "Executando comando de teste AWS CLI..."
	@if aws sts get-caller-identity --query Arn --output text &> /dev/null; then \
		echo "SUCESSO: Credenciais AWS verificadas (Caller Identity ARN: $$(aws sts get-caller-identity --query Arn --output text))."; \
	else \
		echo "ERRO: Falha ao verificar credenciais AWS com 'aws sts get-caller-identity'. Verifique as credenciais e permissões."; \
		exit 1; \
	fi
	@echo "-----------------------------------------------------"
	@echo "Verificação de credenciais AWS concluída."
	@echo ""

generate-tf-vars:
	@echo "-----------------------------------------------------"
	@echo "Verificando a instalação e versão do yq..."
	@echo "-----------------------------------------------------"
	@if command -v yq &> /dev/null; then \
		echo "INFO: Comando 'yq' encontrado no PATH."; \
		YQ_PATH=$$(command -v yq); \
		echo "INFO: yq path: $$YQ_PATH"; \
		YQ_VERSION_OUTPUT=$$(yq --version 2>&1); \
		if [ $$? -eq 0 ]; then \
			echo "SUCESSO: Versão do yq: $$YQ_VERSION_OUTPUT"; \
		else \
			echo "ERRO: 'yq' foi encontrado em '$$YQ_PATH', mas 'yq --version' falhou."; \
			echo "Saída/Erro do comando 'yq --version': $$YQ_VERSION_OUTPUT"; \
			exit 1; \
		fi; \
	else \
		echo "ERRO: Comando 'yq' não encontrado no PATH."; \
		echo "Por favor, instale yq (ex: https://github.com/mikefarah/yq/) e garanta que esteja no PATH."; \
		exit 1; \
	fi
	@echo "-----------------------------------------------------"
	@echo "Verificação do yq concluída com sucesso."
	@echo "-----------------------------------------------------"
	@echo ""
	@echo "-----------------------------------------------------"
	@echo "Gerando arquivo .tfvars para a conta: $(name)..."
	@echo "-----------------------------------------------------"
	@if [ -z "$(name)" ]; then \
		echo "ERRO: Parâmetro 'name' é obrigatório. Uso: make generate-tf-vars name=<account-name>"; \
		exit 1; \
	fi
	@if [ ! -f accounts.yaml ]; then \
		echo "ERRO: Arquivo accounts.yaml não encontrado no diretório atual."; \
		exit 1; \
	fi
	@if ! yq -e '.accounts."$(name)"' accounts.yaml > /dev/null; then \
		echo "ERRO: Conta '$(name)' não encontrada em accounts.yaml."; \
		echo "Contas disponíveis:" ; \
		yq '.accounts | keys | .[]' accounts.yaml; \
		exit 1; \
	fi
	@mkdir -p account
	@rm -f account/default.auto.tfvars
	@echo "name = \"$(name)\"" > account/default.auto.tfvars
	@yq '.accounts."$(name)".env | to_entries | .[] | .key + " = \"" + .value + "\"" ' accounts.yaml | sed -e 's/^"//' -e 's/"$$//' -e 's/\\"/"/g' >> account/default.auto.tfvars
	@echo "SUCESSO: Arquivo account/default.auto.tfvars gerado/atualizado:"
	@cat account/default.auto.tfvars
	@echo "-----------------------------------------------------"
	@echo "Geração do arquivo .tfvars concluída."
	@echo ""

check-root: verify-credentials
	@echo "Executando check-root..."
	cd root && terraform init && terraform validate

install-root: verify-credentials
	@echo "Executando install-root..."
	cd root && terraform init && terraform plan && terraform apply

check-account: verify-credentials generate-tf-vars
	@echo "Executando check-account para: $(name)..."
	@if [ -z "$(name)" ]; then \
		echo "ERRO: Parâmetro 'name' é obrigatório. Uso: make check-account name=<account-name>"; \
		exit 1; \
	fi
	rm -rf account/.terraform account/terraform.tfstate* account/.terraform.lock.hcl account/backend.tf
	@printf 'terraform {\n  backend "s3" {\n    bucket = "giustech.root.terraform"\n    key    = "%s/terraform.tfstate"\n    region = "us-east-1"\n  }\n}\n' "$(name)" > account/backend.tf
	cd account && terraform init -input=false -reconfigure && terraform validate

install-account: verify-credentials generate-tf-vars
	@echo "Executando install-account para: $(name)..."
	@if [ -z "$(name)" ]; then \
		echo "ERRO: Parâmetro 'name' é obrigatório. Uso: make install-account name=<account-name>"; \
		exit 1; \
	fi
	rm -rf account/.terraform account/terraform.tfstate* account/.terraform.lock.hcl account/backend.tf
	@printf 'terraform {\n  backend "s3" {\n    bucket = "giustech.root.terraform"\n    key    = "%s/terraform.tfstate"\n    region = "us-east-1"\n  }\n}\n' "$(name)" > account/backend.tf
	cd account && terraform init -input=false -reconfigure && terraform plan -var="name=$(name)" && terraform apply