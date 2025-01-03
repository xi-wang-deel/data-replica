# Airflow Development Lifecycle

## Intro

This document outlines the development lifecycle of airflow DAGs.

## Development Lifecycle

The Airflow development lifecycle at Deel can be broken down into 2 stages:

##### **1. Local Development**:

This stage takes place locally using the **`aws-mwaa-local-runner`** Docker image.

The goal is to create the initial version of the DAG. Ensure the following:

* No Airflow import errors are present.
* Basic DAG configurations are set up correctly, such as **start_date**, **schedule**, **owner**, **tags**, etc.
* The DAG execute successfully.
* All tasks results are validated.
* Follows [Airflow DAG writing best practices](https://www.astronomer.io/docs/learn/dag-best-practices/)

##### **2. Development Instance**

Once local development is complete and a PR is opened, the associated GitHub Action will automatically run checks and deploy the changes to the Development Airflow instance.

Be mindful that if you change the `requirements.txt`,  `startup.sh` or any file within the `plugins` folder, an airflow restart is required.

The purpose of this stage is to validate the DAG under conditions that closely resemble production. Key focus areas include:

* Verifying integrations with external systems (e.g., Snowflake, APIs).
* Ensuring the DAG runs as expected using real or mock data.
* Detecting and addressing issues that might not surface during local development.
* Validating performance and task dependencies.
* No Airflow import errors are present.

After successfully completing these checks and ensuring the DAG performs reliably, it is ready for deployment to the production environment.

<p align="center">
    <img src="images/airflow_lifecycle.png" width="40%">
</p>
