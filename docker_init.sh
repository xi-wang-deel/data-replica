#!/bin/bash

docker-compose up --build -d 
docker cp $HOME/.dbt/profiles_docker.yml airflow-worker:/home/airflow/dbt/profiles.yml
docker cp $HOME/rsa_snowflake_key.p8 airflow-worker:/home/airflow/dbt/rsa_snowflake_key.p8