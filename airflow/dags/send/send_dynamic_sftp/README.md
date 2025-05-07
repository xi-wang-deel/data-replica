# Dynamic SFTP Export DAG

This Airflow DAG is designed to automate the process of exporting data from Snowflake to an SFTP server. It is highly configurable and dynamically adapts based on the settings in a `config.yaml` file. The DAG performs the following steps:

1. **Executes SQL Queries**: It runs queries against Snowflake to gather data.
2. **Exports Data to CSV**: The query results are exported to a CSV file.
3. **Uploads Files to SFTP**: The generated CSV file is sent to an SFTP server.
4. **Cleans Up Temporary Files**: It deletes any locally stored files after the SFTP upload.

## Table of Contents
- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Setting Up the Configuration File](#setting-up-the-configuration-file)
- [DAG Tasks and Workflow](#dag-tasks-and-workflow)
- [Usage](#usage)
- [License](#license)

## Overview

This Airflow DAG is designed to streamline the process of exporting data from Snowflake to an SFTP server. By reading configurations from a `config.yaml` file in this directory, the DAG is highly flexible and can be customized for various types of data exports. 

The key tasks in the DAG include:
1. **Running SQL Queries**: It fetches data from Snowflake by executing queries stored in the queries directory.
2. **Creating CSV Files**: It stores the query results as CSV files on the local filesystem.
3. **Sending to SFTP**: The CSV files are uploaded to a pre-configured SFTP server using credentials stored in AWS Secrets Manager.
4. **Cleanup**: Temporary files are deleted after the upload to keep the system tidy.

This DAG is particularly useful for automated data exports where data needs to be transferred from Snowflake to SFTP on a regular basis.

## Prerequisites

Before using the DAG, ensure the following:

1. **SFTP Setup**: Ensure an SFTP server is set up to receive files.
2. **AWS Secrets Manager**: Store your SFTP credentials in AWS Secrets Manager for secure access. The secrets need to be stored as a single json object with the expected keys being `hostname`, `username`, `private_key_content`, `password` and `port`. Search for `VERZUIMMAKELAAR_SFTP_AUTH` in our secrets to see an example.

## Setting Up the Configuration File

The core of this DAG’s dynamic functionality lies in the `config.yaml` file. Each entry in the `config.yaml` defines a set of parameters for creating a unique instance of the DAG. These parameters determine how data is queried, processed, and exported to the SFTP server.

### Required Fields in `config.yaml`:
- `name`: A unique identifier for the task group. This will be used in file naming and logging.
- `owner`: The owner of the DAG. This should come from `dbt/models/groups.yml`
- `schedule_interval`: The frequency at which the DAG should run (cron format).
- `description`: A brief description of the DAG's purpose.
- `schema`: The **Outbound Integration** DB schema with your table to be exported.
- `table`: The table in the schema above to be exported.
- `secret`: The key of the AWS secret containing the SFTP credentials. This should be stored as a dictionary with the keys `hostname`, `username`, `password`, `private_key_content`, `port`, and `pub_encrypt_key` if the data should be encrypted.

### Optional Fields
- `client_type`: A string, `sftp` or `ftp`, defaults to `sftp`.
- `append_date`: A boolean, used to check whether we should append the current date/timestamp at the end of the sent file. Defaults to `True`
- `date_format`: A string, Date format to be appended at the end of the file name, defaults to `%Y-%m-%d-%H-%M-%S`
- `data_filters`: A list of string of all the where clauses to be applied while quering the data. Defaults to `None`.
- `file_delimeter`: A string, separator for the file contents, defaults to `,`
- `encrypt_data`: A boolean, used to check whether data should be encrypted. Defaults to `False`. If set to true, there must be a `pub_encrypt_key` in the secret
- `dbt_command`: A string, dbt command to be exxecuted before querying the data.
- `exclude_columns`: A list of strings of columns to exclude in the select statement

### Example `config.yaml`:
```yaml
- name: data_sync
  owner: data_team
  schedule_interval: "0 6 * * *"
  description: "Run data sync tasks and export results to SFTP."
  schema: test_schema
  table: test_table
  sftp_folder_name: "some_sftp_folder/"
  file_prefix: employee_file
  secret: sftp_credentials_key_in_secrets
  encrypt_data: True
  dbt_command: dbt debug
  data_filters: 
    - name='customer'
    - date_trunc('month', created_at) = date_trunc('month', current_timestamp)
  exclude_columns:
    - name
    - created_at
