#!/bin/bash

# if [ "$( docker container inspect -f '{{.State.Status}}' airflow-worker)" != "running" ]; then
if [ ! "$(docker ps -a | grep airflow-worker)" ]; then
    echo "Building the airflow container"
    docker-compose up --build -d 
fi

echo "Refreshing dbt models"
docker cp $HOME/.dbt/profiles_docker.yml airflow-worker:/home/airflow/dbt/profiles.yml
docker cp $HOME/rsa_snowflake_key.p8 airflow-worker:/home/airflow/dbt/rsa_snowflake_key.p8

docker cp dbt/ airflow-worker:/home/airflow/dbt