# Airflow Variables and Connections Export/Import DAGs

These DAGs are used to export and import Airflow Variables and Connections to and from AWS Secrets Manager.

## Instructions

### Exporting Variables and Connections

On the **CURRENT** dev/prod instances, run the `airflow_export_conns_and_vars` DAG. This will export the Variables and Connections to AWS Secrets Manager under the following keys:

* `<environment>_airflow_vars`
* `<environment>_airflow_conns`

### Importing Variables and Connections

On the **NEW** dev/prod instances, run the `airflow_import_conns_and_vars` DAG. This will import the Variables and Connections from AWS Secrets Manager using the keys:

* `<environment>_airflow_vars`
* `<environment>_airflow_conns`

### Steps to Export

1. Navigate to the Airflow UI on the **CURRENT** instance.
2. Trigger the `airflow_export_conns_and_vars` DAG.
3. Monitor the DAG run to ensure it completes successfully.
4. Verify that the Variables and Connections are stored in AWS Secrets Manager under the appropriate keys.

### Steps to Import

1. Navigate to the Airflow UI on the **NEW** instance.
2. Trigger the `airflow_import_conns_and_vars` DAG.
3. Monitor the DAG run to ensure it completes successfully.
4. Verify that the Variables and Connections are imported correctly from AWS Secrets Manager.

### Notes

- Ensure that the AWS Secrets Manager permissions are correctly configured to allow access from both the **CURRENT** and **NEW** instances.
- The `<environment>` placeholder should be replaced with the appropriate environment identifier (e.g., `dev`, `prod`).
- The files are encrypted using a fernet key. The key will be stored in the aws secrets under the `<airflow_env>_fernet_key`.
