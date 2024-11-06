#!/bin/sh

echo "Running startup script to install libraries that are not in airflow constraints.";
sudo pip install dbt-core==1.8.0 dbt-snowflake==1.8.0 airflow-provider-fivetran-async==2.0.0 slack_bolt==1.20.1 nltk==3.8.1||\
pip3 install dbt-core==1.8.0 dbt-snowflake==1.8.0 airflow-provider-fivetran-async==2.0.0 slack_bolt==1.20.1 nltk==3.8.1;
sudo pip install lookml==3.0.3 --no-deps ||\
pip3 install lookml==3.0.3 --no-deps;
