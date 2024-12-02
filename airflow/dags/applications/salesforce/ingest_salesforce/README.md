**ingest_salesforce DAG**

### Overview

This Airflow DAG is designed to ingest data from Snowflake into Salesforce. The job extracts data from DBT tables in Outbound_Integrations, make it into a csv, and ingests it into the target objects in the salesforce.

### Custom Parameters

- `salesforce_objects`: The name of the Salesforce object to ingest (e.g., `Account`, `Legal_entities`).
- `full_refresh`: Default is False, Enable it to do full refresh.
