AWS_CONFIG_FILE := $(HOME)/.aws/config
DEEL_DEV_FILES := $(HOME)/.deel_developer_files
AIRFLOW_SCRIPT := $(DEEL_DEV_FILES)/airflow.sh
BASHRC := $(HOME)/.bashrc
ZSHRC := $(HOME)/.zshrc
AIRFLOW_VERSION := 2_10_3

.PHONY: all check_aws_cli create_config create_script create_aliases

all: check_aws_cli create_config create_script create_aliases

check_aws_cli:
	@which aws > /dev/null 2>&1 || { echo "AWS CLI not installed. Please install it."; exit 1; }


generate_profiles:
	@echo "[sso-session deel-sso]" > $(AWS_CONFIG_FILE); \
	echo "sso_start_url = https://deel-sso.awsapps.com/start#/" >> $(AWS_CONFIG_FILE); \
	echo "sso_region = eu-west-1" >> $(AWS_CONFIG_FILE); \
	echo "sso_registration_scopes = sso:account:access" >> $(AWS_CONFIG_FILE); \
	echo "" >> $(AWS_CONFIG_FILE); \
	echo "[profile dev-airflow]" >> $(AWS_CONFIG_FILE); \
	echo "sso_session = deel-sso" >> $(AWS_CONFIG_FILE); \
	echo "sso_account_id = 337345247645" >> $(AWS_CONFIG_FILE); \
	echo "sso_role_name = Data" >> $(AWS_CONFIG_FILE); \
	echo "region = eu-west-1" >> $(AWS_CONFIG_FILE); \
	echo "output = json" >> $(AWS_CONFIG_FILE); \
	echo "" >> $(AWS_CONFIG_FILE); \
	echo "[profile prod-airflow]" >> $(AWS_CONFIG_FILE); \
	echo "sso_session = deel-sso" >> $(AWS_CONFIG_FILE); \
	echo "sso_account_id = 221581667315" >> $(AWS_CONFIG_FILE); \
	echo "sso_role_name = Data" >> $(AWS_CONFIG_FILE); \
	echo "region = eu-west-1" >> $(AWS_CONFIG_FILE); \
	echo "output = json" >> $(AWS_CONFIG_FILE);

create_config:
	@if [ -f $(AWS_CONFIG_FILE) ]; then \
		read -p "$(AWS_CONFIG_FILE) exists. Do you want to overwrite it? (y/n): " choice; \
		if [ "$$choice" = "y" ]; then \
			$(MAKE) generate_profiles && echo "AWS config file $(AWS_CONFIG_FILE) overwritten successfully."; \
		else \
			$(MAKE) generate_profiles AWS_CONFIG_FILE=$(HOME)/.aws/config_mwaa && \
			echo "Profiles generated in $(HOME)/.aws/config_mwaa. Please manually add the profiles to $(AWS_CONFIG_FILE)."; \
		fi \
	else \
		mkdir -p $(HOME)/.aws; \
		$(MAKE) generate_profiles && echo "AWS config file $(AWS_CONFIG_FILE) created successfully."; \
	fi

create_script:
	@if [ ! -d $(DEEL_DEV_FILES) ]; then \
		mkdir -p $(DEEL_DEV_FILES); \
	fi
	@echo "#!/bin/bash" > $(AIRFLOW_SCRIPT); \
	echo "ENVIRONMENT=\$$1" >> $(AIRFLOW_SCRIPT); \
	echo "if [ \"\$$ENVIRONMENT\" != \"prod\" ] && [ \"\$$ENVIRONMENT\" != \"dev\" ]; then" >> $(AIRFLOW_SCRIPT); \
	echo "  echo \"Invalid environment: \$$ENVIRONMENT. Please use 'prod' or 'dev'.\"" >> $(AIRFLOW_SCRIPT); \
	echo "  exit 1" >> $(AIRFLOW_SCRIPT); \
	echo "fi" >> $(AIRFLOW_SCRIPT); \
	echo "if [ \"\$$ENVIRONMENT\" = \"prod\" ]; then" >> $(AIRFLOW_SCRIPT); \
	echo "  ENV_NAME=airflow-prod_$(AIRFLOW_VERSION)" >> $(AIRFLOW_SCRIPT); \
	echo "  PROFILE_NAME=prod-airflow" >> $(AIRFLOW_SCRIPT); \
	echo "else" >> $(AIRFLOW_SCRIPT); \
	echo "  ENV_NAME=airflow-dev_$(AIRFLOW_VERSION)" >> $(AIRFLOW_SCRIPT); \
	echo "  PROFILE_NAME=dev-airflow" >> $(AIRFLOW_SCRIPT); \
	echo "fi" >> $(AIRFLOW_SCRIPT); \
	echo "if ! aws sts get-caller-identity --profile \$$PROFILE_NAME &> /dev/null; then" >> $(AIRFLOW_SCRIPT); \
	echo "  echo \"No active AWS session found for profile \$$PROFILE_NAME. Attempting to login...\"" >> $(AIRFLOW_SCRIPT); \
	echo "  aws sso login --profile \$$PROFILE_NAME" >> $(AIRFLOW_SCRIPT); \
	echo "  if ! aws sts get-caller-identity --profile \$$PROFILE_NAME &> /dev/null; then" >> $(AIRFLOW_SCRIPT); \
	echo "    echo \"Failed to login to AWS SSO for profile \$$PROFILE_NAME. Please try again.\"" >> $(AIRFLOW_SCRIPT); \
	echo "    exit 1" >> $(AIRFLOW_SCRIPT); \
	echo "  fi" >> $(AIRFLOW_SCRIPT); \
	echo "fi" >> $(AIRFLOW_SCRIPT); \
	echo "HOST=airflow-webserver.\$$ENVIRONMENT.deel" >> $(AIRFLOW_SCRIPT); \
	echo "YOUR_URL=\"https://\$$HOST/aws_mwaa/aws-console-sso?login=true#\"" >> $(AIRFLOW_SCRIPT); \
	echo "WEB_TOKEN=\$$(aws mwaa create-web-login-token --profile \$$PROFILE_NAME --name \$$ENV_NAME --query WebToken --output text)" >> $(AIRFLOW_SCRIPT); \
	echo "echo \"\$$YOUR_URL\$$WEB_TOKEN\"" >> $(AIRFLOW_SCRIPT); \
	chmod +x $(AIRFLOW_SCRIPT) && echo "Script created successfully at $(AIRFLOW_SCRIPT)."

create_aliases:
	@if [ -f $(BASHRC) ]; then \
		grep -qxF "alias airflow-login-prod='$(AIRFLOW_SCRIPT) prod'" $(BASHRC) || echo "alias airflow-login-prod='$(AIRFLOW_SCRIPT) prod'" >> $(BASHRC); \
		grep -qxF "alias airflow-login-dev='$(AIRFLOW_SCRIPT) dev'" $(BASHRC) || echo "alias airflow-login-dev='$(AIRFLOW_SCRIPT) dev'" >> $(BASHRC); \
		echo "Aliases added to $(BASHRC)."; \
		source ~/.bashrc; \
	fi
	@if [ -f $(ZSHRC) ]; then \
		grep -qxF "alias airflow-login-prod='$(AIRFLOW_SCRIPT) prod'" $(ZSHRC) || echo "alias airflow-login-prod='$(AIRFLOW_SCRIPT) prod'" >> $(ZSHRC); \
		grep -qxF "alias airflow-login-dev='$(AIRFLOW_SCRIPT) dev'" $(ZSHRC) || echo "alias airflow-login-dev='$(AIRFLOW_SCRIPT) dev'" >> $(ZSHRC); \
		echo "Aliases added to $(ZSHRC)."; \
		source ~/.zshrc; \
	fi
