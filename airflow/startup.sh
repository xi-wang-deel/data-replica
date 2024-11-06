#!/bin/sh

echo "Running startup script to install libraries that are not in airflow constraints.";
sudo pip install dbt-core==1.8.0 dbt-snowflake==1.8.0 ||\
pip3 install dbt-core==1.8.0 dbt-snowflake==1.8.0;
sudo pip install lookml==3.0.3 --no-deps ||\
pip3 install lookml==3.0.3 --no-deps;
