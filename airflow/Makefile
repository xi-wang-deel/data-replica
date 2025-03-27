AWS_CONFIG_FILE := $(HOME)/.aws/config
AIRFLOW_SCRIPT := $(PWD)/airflow_login.sh
AIRFLOW_VERSION := $(shell cat VERSION | tr . _)
ALIAS := "alias airflow-login='$(AIRFLOW_SCRIPT)'"
BASHRC := $(HOME)/.bashrc
ZSHRC := $(HOME)/.zshrc

.PHONY: all check_aws_cli create_config create_aliases usage

all: check_aws_cli create_config create_aliases
	@$(MAKE) usage

usage:
	@echo "To login to Airflow, run 'airflow-login <prod|dev>' in a new terminal window."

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

create_aliases:
	@if [ -f $(BASHRC) ]; then \
		sed -i '' '/^alias airflow-login/d' $(BASHRC); \
		echo $(ALIAS) >> $(BASHRC); \
		echo "Aliases added to $(BASHRC)."; \
	else \
		echo "Warning: $(BASHRC) not found. Skipping Bash configuration."; \
	fi
	@if [ -f $(ZSHRC) ]; then \
		sed -i '' '/^alias airflow-login/d' $(ZSHRC); \
		echo $(ALIAS) >> $(ZSHRC); \
		echo "Aliases added to $(ZSHRC)."; \
	else \
		echo "Warning: $(ZSHRC) not found. Skipping Zsh configuration."; \
	fi
