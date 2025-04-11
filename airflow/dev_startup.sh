echo "Running startup script on the Airflow $MWAA_AIRFLOW_COMPONENT.";
if [[ "${MWAA_AIRFLOW_COMPONENT}" == "webserver" ]]
then    
    export AIRFLOW__SENTRY__SENTRY_ON=true
    exit 0
fi
export AIRFLOW__SENTRY__SENTRY_ON=false

echo "Running startup script to install libraries";
sudo pip install looker-sdk==23.20.1 paramiko==3.4.0 dbt-adapters==1.11.0 dbt-core==1.8.0 dbt-snowflake==1.8.0 dbt-bigquery==1.8.0 snowflake-connector-python==3.6.0 "snowflake-connector-python[pandas]==3.6.0" ||\
pip3 install looker-sdk==23.20.1 paramiko==3.4.0 dbt-adapters==1.11.0 dbt-core==1.8.0 dbt-snowflake==1.8.0 dbt-bigquery==1.8.0 snowflake-connector-python==3.6.0 "snowflake-connector-python[pandas]==3.6.0";
sudo pip install pydantic==2.5.3 networkx==3.2.1 cron-descriptor==1.4.0 PyGithub~=2.1.1 ||\
pip3 install pydantic==2.5.3 networkx==3.2.1 cron-descriptor==1.4.0 PyGithub~=2.1.1;
pip3 install sentry-sdk==1.39.2;
sudo pip install lookml==3.0.3 --no-deps ||\
pip3 install lookml==3.0.3 --no-deps;
