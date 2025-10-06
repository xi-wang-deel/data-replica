# Airflow Development Instance

## Intro

The Airflow development instance is designed as a replica of the production environment, with one key difference: all Snowflake connections are configured to point to the development Snowflake databases.

This instance should be used to thoroughly test and validate your changes before deploying them to production.

## Deployment workflow

The deployment of modified DAGs is managed through GitHub Actions. When a pull request (PR) is created, the associated workflow checks for changes to Airflow files. If such changes are detected, the `airflow_tests` job is triggered, and the modified files are uploaded to their respective locations in the s3://deel-data/airflow-dev/ bucket.

In addition, any changes to dbt files will automatically trigger a synchronization of the corresponding dbt updates.

For changes made to Airflow configuration files (e.g.: `startup.sh` , `requirements.txt`) a restart of the Airflow instance is required to apply the updates.

Refer to the workflow below for more details:

<p align="center">
    <img src="images/airflow_tests_ci_job.png" width="75%">
</p>

## Validation tests

Validation tests are conducted at the DAG level using [Airflow Cluster Policies](https://airflow.apache.org/docs/apache-airflow/stable/administration-and-deployment/cluster-policies.html#airflow.policies.get_airflow_context_vars).

These policies enable validations at both the DAG and task levels during Airflow DAG parsing. You can review the implementation of these policies in the file: [airflow/plugins/airflow_local_settings.py](https://github.com/letsdeel/data/blob/master/airflow/plugins/airflow_local_settings.py).
