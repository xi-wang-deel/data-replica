import os

connections = [
    {
        "conn_id": "s3_conn",
        "conn_type": "s3",
        "description": "",
        "host": "",
        "login": "",
        "password": None,
        "schema": "",
        "port": None,
        "extra": {
            "aws_access_key_id": "",
            "aws_secret_access_key": ""
            }
    },
    {
        "conn_id": "slack_conn_api",
        "conn_type": "slack",
        "password": os.environ.get("SLACK_AIRFLOW_TOKEN"),
    },
    {
        "conn_id": "snowflake_conn",
        "conn_type": "snowflake",
        "host": "dd28057.eu-west-1.snowflakecomputing.com",
        "schema": "API",
        "login": os.environ.get("EMAIL"),
        "password": os.environ.get("PARAPHRASE"),
        "extra": {
            "extra__snowflake__account": "dd28057",
            "extra__snowflake__database": "DEV_RAW",
            "extra__snowflake__insecure_mode": False,
            "extra__snowflake__private_key_content": "",
            "extra__snowflake__private_key_file": "/usr/local/deel_user_files/rsa_snowflake_key.p8",
            "extra__snowflake__region": "eu-west-1",
            "extra__snowflake__role": "DEVELOPER",
            "extra__snowflake__warehouse": "DEV",
            "private_key": "/usr/local/deel_user_files/rsa_snowflake_key.p8",
            "passphrase": os.environ.get("PASSPHRASE"),
            "account": "dd28057",
            "region": "eu-west-1",
            "user": os.environ.get("EMAIL"),
            "password": os.environ.get("PARAPHRASE"),
        }
    },
    {
        "conn_id": "snowflake_load_conn",
        "conn_type": "snowflake",
        "host": "dd28057.eu-west-1.snowflakecomputing.com",
        "schema": "API",
        "login": os.environ.get("EMAIL"),
        "password": os.environ.get("PARAPHRASE"),
        "extra": {
            "extra__snowflake__account": "dd28057",
            "extra__snowflake__database": "DEV_RAW",
            "extra__snowflake__insecure_mode": False,
            "extra__snowflake__private_key_content": "",
            "extra__snowflake__private_key_file": "/usr/local/deel_user_files/rsa_snowflake_key.p8",
            "extra__snowflake__region": "eu-west-1",
            "extra__snowflake__role": "DEVELOPER",
            "extra__snowflake__warehouse": "",
            "private_key": "/usr/local/deel_user_files/rsa_snowflake_key.p8",
            "passphrase": os.environ.get("PASSPHRASE"),
            "account": "dd28057",
            "region": "eu-west-1",
            "user": os.environ.get("EMAIL"),
            "password": os.environ.get("PARAPHRASE"),
        }
    },

]

variables = {
    "dags_home": "/usr/local/airflow/dags/",
    "dbt_home": "/usr/local/airflow/dbt/",
    "delete_dups_query": "",
    "delete_dups_zendesk_metrics_events": "",
    "health_care_provider_config": [],
    "is_prod": False,
    "jira_api_bf_audit_logs_start_dt": "",
    "s3_bucket": "deel-data-dev",
    "s3_dbt_folder": "dbt_docs_dev",
    "sandbox_env_config": {
        "databases": [
            "TRANSFORMATION",
            "ANALYTICS",
            "OUTBOUND_INTEGRATIONS",
            "PEOPLE_ANALYTICS"
        ],
        "manual_config": False,
        "prefixes": [
            "LeonardoH"
        ]
    },
    "snowflake_dev_dbs": "transformation,analytics,outbound_integrations,raw,people_analytics",
    "speedcurve_urls": 3972352,
    "sql_home": "/usr/local/airflow/sql/"
}
