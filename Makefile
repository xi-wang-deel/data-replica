.PHONY: clean help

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

prepare-dbt: init-dbt-dir setup-env-vars ## Prepare the environment to run dbt locally

init-dbt-dir:
	@echo "Creating .dbt directory if it doesn't exist..." 
	test -d ~/.dbt || mkdir ~/.dbt 
	@echo "Creating or verifying profiles.yml..." 
	test -f ~/.dbt/profiles.yml || touch ~/.dbt/profiles.yml 
	@echo "To edit the profiles.yml file, run `code ~/.dbt/profiles.yml`"

setup-env-vars: verify-zshrc
	@echo "Exporting Snowflake environment variables to ~/.zshrc..." 
	@echo "export SNOWFLAKE_ANALYTICS_DB=$(SNOWFLAKE_ANALYTICS_DB)" >> ~/.zshrc 
	@echo "export SNOWFLAKE_TRANSFORMATION_DB=$(SNOWFLAKE_TRANSFORMATION_DB)" >> ~/.zshrc 
	@echo "export SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB=$(SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB)" >> ~/.zshrc 
	@echo "Updated ~/.zshrc with Snowflake environment variables"

verify-zshrc:
	@test -f ~/.zshrc || (echo "Creating ~/.zshrc file..." && touch ~/.zshrc)

####################################################################################################################
# Setup sqlfluff

prepare-sqlfluff: ## Prepare the environment to run sqlfluff locally
	@echo "Copying .sqlfluff file to user directory..." 
	cp dbt/.sqlfluff ~/ 
	@echo "Modifying .sqlfluff in user directory..." 
	sed -i.bak '/\[sqlfluff:templater:dbt\]/,/\[/{/project_dir/ s/=.*/= dbt\//; /profiles_dir/d;}' ~/.sqlfluff 
	@echo "Modification done"