.PHONY: clean help create-virtualenv install-requirements

####################################################################################################################
# Vars

SNOWFLAKE_ANALYTICS_DB=DEV_ANALYTICS
SNOWFLAKE_TRANSFORMATION_DB=DEV_TRANSFORMATION
SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB=DEV_OUTBOUND_INTEGRATIONS

####################################################################################################################
# Help

help: ## Print all commands (including this one)
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
	
####################################################################################################################
# Create a Virtual Environment

venv-setup: create-virtualenv install-requirements ## Create a virtual environment and installs requirements

create-virtualenv:
	@echo "Creating virtual environment with python3.10..."
	test -d venv || python3.10 -m venv venv

install-requirements:
	@echo "Installing requirements..."
	. venv/bin/activate && pip install -r dev_requirements.txt

clean: ## Remove the virtual environment directory
	@echo "Cleaning up virtual environment..."
	rm -rf venv

####################################################################################################################
# Setup dbt Environment

setup-local: setup-local-dbt setup-zshrc ## Create the files required to run dbt locally

setup-local-dbt: 
	@echo "creating .dbt directory" && \
	test -d ~/.dbt || mkdir ~/.dbt && \
	@echo "creating profiles.yml" && \
	test ~/.dbt/profiles.yml || touch ~/.dbt/profiles.yml && \
	@echo "to edit the profiles.yml file, run `code ~/.dbt/profiles.yml`"

setup-zshrc:
	@test -f ~/.zshrc || (echo "Creating ~/.zshrc file..." && touch ~/.zshrc)
	@echo "export SNOWFLAKE_ANALYTICS_DB=$(SNOWFLAKE_ANALYTICS_DB)" >> ~/.zshrc
	@echo "export SNOWFLAKE_TRANSFORMATION_DB=$(SNOWFLAKE_TRANSFORMATION_DB)" >> ~/.zshrc
	@echo "export SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB=$(SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB)" >> ~/.zshrc
	@echo "updated ~/.zshrc with Snowflake environment variables."