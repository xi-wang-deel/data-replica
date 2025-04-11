#!/bin/sh

echo "Running startup script on the Airflow $MWAA_AIRFLOW_COMPONENT.";
if [[ "${MWAA_AIRFLOW_COMPONENT}" == "webserver" ]]
then    
    export AIRFLOW__SENTRY__SENTRY_ON=true
    exit 0
fi

## Enable Sentry Integration
export AIRFLOW__SENTRY__SENTRY_ON=true

# copy the cluster policies to the config folder.
echo "Copying the cluster policies to the config folder.";
cp "${AIRFLOW_HOME}/plugins/airflow_local_settings.py" ${AIRFLOW_HOME}/config/airflow_local_settings.py;

echo "Installing requirements that are not in the constraints file.";
echo "Running startup script to install libraries that are not in airflow constraints.";
sudo pip install dbt-core==1.8.0 dbt-snowflake==1.8.0 dbt-bigquery==1.8.0 ||\
pip3 install dbt-core==1.8.0 dbt-snowflake==1.8.0 dbt-bigquery==1.8.0;
sudo pip install lookml==3.0.3 --no-deps ||\
pip3 install lookml==3.0.3 --no-deps;
