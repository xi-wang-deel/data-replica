#!/bin/bash

echo "Compiling dbt"
cd dbt; dbt compile; cd ..;

if [ ! "$(docker ps -a | grep airflow-worker)" ]; then
    echo "Building the airflow container"
    docker-compose up --build -d 
fi

echo "Refreshing dbt models in container"
docker cp dbt/ airflow-worker:/opt/airflow/dags/dbt
docker cp $HOME/.dbt/profiles_docker.yml airflow-worker:/opt/airflow/dags/dbt/profiles.yml
docker cp $HOME/rsa_snowflake_key.p8 airflow-worker:/opt/airflow/dags/dbt/rsa_snowflake_key.p8
