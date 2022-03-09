FROM apache/airflow:2.2.2-python3.7

# Upgrade pip and install requirements
RUN python3 -m pip install --upgrade pip
COPY ./airflow/requirements.txt ./requirements.txt
RUN pip3 install -r requirements.txt

RUN mkdir /opt/airflow/dbt

# Create and copy the sql folder
RUN mkdir /opt/airflow/sql
COPY ./sql /opt/airflow/sql

# Add other python packages included in MWAA
RUN pip3 install apache-airflow-providers-amazon==2.4.0

# Update and install git
# This is here so that sys_checks runs successfully
# Remove to increase build speed
USER root
RUN chmod 777 /opt/airflow/dbt
# RUN chmod 777 /opt/airflow/sql
RUN apt-get update && apt-get install -y git
