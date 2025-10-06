#!/bin/sh

# this one will be managed via airflow configs.
# export AIRFLOW__SENTRY__SENTRY_ON="true"

echo "MWAA_AIRFLOW_COMPONENT: $MWAA_AIRFLOW_COMPONENT"
# In the local airflow the MWAA_AIRFLOW_COMPONENT is empty, so this will ensure that the script is run in the local environment.
if [[ -n "${MWAA_AIRFLOW_COMPONENT}" && "${MWAA_AIRFLOW_COMPONENT}" == "webserver" ]]
then
    echo "No actions needed on the Airflow webserver. Exiting..."    
    exit 0
fi

export DBT_VENV_PATH="$(pwd)/dbt-venv"

echo "------------------------------"
echo "Installing virtual Python env"
echo "------------------------------"

pip3 install --upgrade pip

echo "Current Python version:"
python3 --version 
echo "..."

sudo pip3 install --user virtualenv
sudo python3 -m venv "${DBT_VENV_PATH}"
sudo chmod -R 777 $DBT_VENV_PATH/*


echo "------------------------------"
echo "Activating venv in: $DBT_VENV_PATH"
echo "------------------------------"

source "${DBT_VENV_PATH}/bin/activate"
pip3 list

echo "------------------------------"
echo "Installing libraries..."
echo "------------------------------"

# do not use sudo, as it will install outside the venv
pip3 install  dbt-core==1.9.4 dbt-adapters==1.14.5 dbt-bigquery==1.9.2 dbt-snowflake==1.9.0 certifi==2025.1.31

echo "------------------------------"
echo "Venv libraries..."
echo "------------------------------"

pip3 list
dbt --version

echo "------------------------------"
echo "Creating dbt command wrapper..."
echo "------------------------------"

# this allows to call dbt commands outside the venv
DBT_WRAPPER_PATH="/usr/local/bin/dbt"
sudo bash -c "cat > $DBT_WRAPPER_PATH" << EOF
#!/bin/bash
# Wrapper script to run dbt commands from the segregated virtual environment
DBT_VENV_PATH="${DBT_VENV_PATH}"
source "$DBT_VENV_PATH/bin/activate"
dbt "\$@"
EXIT_CODE=\$?  # Capture the exit code of the dbt command
deactivate
exit \$EXIT_CODE  # Exit with the same code as the dbt command
EOF

sudo chmod +x $DBT_WRAPPER_PATH
echo "DBT wrapper created at $DBT_WRAPPER_PATH"

echo "------------------------------"
echo "Deactivating venv..."
echo "------------------------------"

deactivate
echo "venv deactivated."

echo "------------------------------"
echo "Installing lookml..."
echo "------------------------------"
pip3 install lookml==3.0.3 --no-deps

echo "------------------------------"
echo "Installing Estuary Flow CLI..."
echo "------------------------------"

sudo curl -o /usr/local/bin/flowctl -L 'https://github.com/estuary/flow/releases/latest/download/flowctl-x86_64-linux' && sudo chmod +x /usr/local/bin/flowctl