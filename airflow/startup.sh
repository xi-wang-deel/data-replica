#!/bin/sh

## Enable Sentry Integration
export AIRFLOW__SENTRY__SENTRY_ON=true

# copy the cluster policies to the config folder.
echo "Copying the cluster policies to the config folder.";
cp "${AIRFLOW_HOME}/plugins/airflow_local_settings.py" ${AIRFLOW_HOME}/config/airflow_local_settings.py;

echo "Installing requirements that are not in the constraints file.";
echo "Running startup script to install libraries that are not in airflow constraints.";
sudo pip install dbt-adapters==1.11.0 dbt-core==1.8.0 dbt-snowflake==1.8.0 airflow-provider-fivetran-async==2.0.0 slack_bolt==1.20.1 nltk==3.8.1||\
pip3 install dbt-adapters==1.11.0 dbt-core==1.8.0 dbt-snowflake==1.8.0 airflow-provider-fivetran-async==2.0.0 slack_bolt==1.20.1 nltk==3.8.1;
sudo install sentry-sdk==1.39.2 ||\
pip3 install sentry-sdk==1.39.2;
sudo pip install lookml==3.0.3 --no-deps ||\
pip3 install lookml==3.0.3 --no-deps;
