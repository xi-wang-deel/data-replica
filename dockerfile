FROM apache/airflow:2.0.2-python3.7

# Upgrade pip and install requirements
RUN python3 -m pip install --upgrade pip
COPY ./airflow/requirements.txt ./requirements.txt
RUN pip3 install -r requirements.txt

# Create and copy the dbt folder
RUN mkdir /home/airflow/dbt
COPY ./dbt /home/airflow/dbt

# Create and copy the sql folder
RUN mkdir /home/airflow/sql
COPY ./sql /home/airflow/sql

# Create and copy the ochestration folder
RUN mkdir /home/airflow/orchestration
COPY ./orchestration /home/airflow/orchestration

# Copy entrypoint
COPY ./docker_entrypoint.sh ./entrypoint.sh

# Add other python packages included in MWAA
RUN pip3 install apache-airflow-providers-amazon==1.4.0
# RUN pip3 install apache-airflow-providers-slack[http]==3.0.0

# ENTRYPOINT sh ./entrypoint.sh
ENV DBT_PROFILES_DIR /home/airflow/dbt
RUN python3 /home/airflow/orchestration/dbt_cd/pickle_tests.py

# Update and install git
# This is here so that sys_checks runs successfully
# Remove to increase build speed
USER root
RUN apt-get update && apt-get install -y git
