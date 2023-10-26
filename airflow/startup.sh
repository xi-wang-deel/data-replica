#!/bin/sh

echo "Running startup script to install libraries"
sudo pip install airflow-provider-fivetran airflow-provider-fivetran-async looker-sdk==23.10.0 paramiko==3.2.0 dbt-core==1.6.0 dbt-snowflake==1.6.0 snowflake-connector-python snowflake-connector-python[pandas]
sudo pip install pandas pydantic==1.10.11 networkx==3.1 cron-descriptor==1.4.0