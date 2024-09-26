# Airflow DAGs
This directory contains our Airflow DAGs.
We follow a convention to prefix our DAGs. The prefix is based on what the DAG primarily do.

## Current dag prefixes 
- adhoc - prefix for adhoc DAGs that are run on demand and not on a schedule
- airflow - DAGs that query the Airflow DB or do some operation in within airflow
- dbt - DAGs that run a set of dbt models. This is regardless of whether the dag has a fivetran job to refresh tables. This DAGs run vertical-specific models
- dbt_core - a subset of dbt prefixed DAGs. These DAGs run company wide models and we tend to give more attention to these DAGs
- fivetran - These DAGs do some operation in fivetran, but do not run dbt 
- looker - run looker operations
- read - these DAGs get data from sources other than fivetran into the warehouse, such as APIs and buckets. They are suffixed with the source e.g read_jira_users_api
- send - These DAGs send/dump data to an external destination. They are suffixed with the destination e.g send_coralogix_s3
- snowflake - these DAGs do some operation in snowflake
- test - test DAGs
- z_alert - these DAGs send alerts to slack. This prefix is automatically added from the slack config file. z_ added to ensure they appear last in the list of DAGs

## File structure
Each DAG should live in its own folder. The folder name should be the dag ID and should be referenced to in the dag_id definition using a funtion for consistency.
Inside the folder
- `__init__.py` file with the definition of the DAG
- Python (or other) files with the functions used in the DAG
