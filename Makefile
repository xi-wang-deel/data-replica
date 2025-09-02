.PHONY: clean help

####################################################################################################################
# Vars

SNOWFLAKE_ANALYTICS_DB=DEV_ANALYTICS
SNOWFLAKE_TRANSFORMATION_DB=DEV_TRANSFORMATION
SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB=DEV_OUTBOUND_INTEGRATIONS
SNOWFLAKE_PEOPLE_ANALYTICS_DB=DEV_ANALYTICS
SNOWFLAKE_DATA_SCIENCE_DB=DEV_DATA_SCIENCE
SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB=DEV_CUSTOMER_ANALYTICS_REPORTING

####################################################################################################################
# Help

help: ## Print all commands (including this one)
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

####################################################################################################################
# Create a Virtual Environment

venv-setup: clean create-virtualenv install-requirements ## Create a virtual environment and installs requirements

clean: ## Remove the virtual environment directory
	@echo "Cleaning up virtual environment..."
	rm -rf venv

create-virtualenv:
	@echo "Creating virtual environment with python3.10..."
	test -d venv || python3.10 -m venv venv

install-requirements:
	@echo "Installing requirements..."
	. venv/bin/activate && pip3 install -r dev_requirements.txt && pip install -e . && touch .env && pre-commit install --install-hooks

####################################################################################################################
# Setup dbt Environment

prepare-dbt: init-dbt-dir setup-env-vars ## Prepare the environment to run dbt locally

init-dbt-dir:
	@echo "Creating .dbt directory if it doesn't exist..." 
	test -d ~/.dbt || mkdir ~/.dbt 
	@echo "Creating or verifying profiles.yml..." 
	test -f ~/.dbt/profiles.yml || touch ~/.dbt/profiles.yml 
	@echo "To edit the profiles.yml file, run `open ~/.dbt/profiles.yml`"

setup-env-vars: verify-zshrc
	@echo "Exporting Snowflake environment variables to ~/.zshrc..."
	@for var in SNOWFLAKE_ANALYTICS_DB SNOWFLAKE_TRANSFORMATION_DB SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB SNOWFLAKE_PEOPLE_ANALYTICS_DB SNOWFLAKE_DATA_SCIENCE_DB SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB; do \
		grep -q "export $$var=" ~/.zshrc || echo "export $$var=$${!var}" >> ~/.zshrc; \
	done
	@grep -q "export DBT_PROFILES_DIR=" ~/.zshrc || echo "export DBT_PROFILES_DIR=~/.dbt" >> ~/.zshrc
	@grep -q "export DBT_PROJECT_DIR=" ~/.zshrc || echo "export DBT_PROJECT_DIR=$(shell pwd)/dbt" >> ~/.zshrc
	@grep -q 'export PATH=$(PATH):/usr/local/lib/node_modules' ~/.zshrc || echo 'export PATH=$(PATH):/usr/local/lib/node_modules' >> ~/.zshrc
	@grep -q 'export PATH=$(PATH):$(npm config get prefix)/bin' ~/.zshrc || echo 'export PATH=$(PATH):$(npm config get prefix)/bin' >> ~/.zshrc

	@grep -q "alias dbtc=" ~/.zshrc || echo "alias dbtc='dbt --cache-selected-only'" >> ~/.zshrc
	@echo "Updated ~/.zshrc with Snowflake environment variables (if not already present)"

verify-zshrc:
	@test -f ~/.zshrc || (echo "Creating ~/.zshrc file..." && touch ~/.zshrc)

dbt-env-switch:
	@sed -i '' "/^alias prepare-dbt-dev-env=/d" ~/.zshrc
	@echo "alias prepare-dbt-dev-env='export SNOWFLAKE_ANALYTICS_DB=DEV_ANALYTICS \
	export SNOWFLAKE_TRANSFORMATION_DB=DEV_TRANSFORMATION \
	export SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB=DEV_OUTBOUND_INTEGRATIONS \
	export SNOWFLAKE_PEOPLE_ANALYTICS_DB=DEV_ANALYTICS \
	export SNOWFLAKE_DATA_SCIENCE_DB=DEV_DATA_SCIENCE \
	export SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB=DEV_CUSTOMER_ANALYTICS_REPORTING'" \
	 >> ~/.zshrc
	@sed -i '' "/^alias prepare-dbt-sand-env=/d" ~/.zshrc
	@echo "alias prepare-dbt-sand-env='source ~/.zshrc'" >> ~/.zshrc
