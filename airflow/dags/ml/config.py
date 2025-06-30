import os
import json
import logging
from datetime import datetime, timedelta

from dag_owners.owners import get_owner

from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.aws_utils import Secrets

log = logging.getLogger("airflow.task")

dag_default_args = {
    "owner": get_owner("fintech_ic_forecast"),
    "depends_on_past": False,
    "start_date": datetime(2024, 9, 23),
    "retries": 1,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retry_delay": timedelta(minutes=1)
}

tags = ["data_science", "ml"]

requirements = ["neuralprophet==0.9.0"]

venv_cache_path = "/tmp/virtual-envs/data_science/"


def get_snowflake_credentials():
    """
    Builds the Airflow Connection Parameters based on the
    environment.
    """

    airflow_env = os.getenv("AIRFLOW_ENV", "dev")

    if airflow_env == "prod":
        secret_name = "SF_PROD_AIRFLOW_PROD_AIRFLOW_UPGRADE_USER"
    elif airflow_env == "dev":
        secret_name = "SF_PROD_AIRFLOW_DEV_DEV_AIRFLOW_USER"
    elif airflow_env == "local":
        secret_name = "SF_LOCAL_AIRFLOW_USER"
    else:
        raise ValueError(f"Invalid AIRFLOW_ENV: {airflow_env}. Expected 'prod', 'dev', or 'local'.")

    log.info(f"Fetching Snowflake credentials for environment: {airflow_env} from secret '{secret_name}'")
    credentials = json.loads(Secrets.get_secret(secret_name))

    snowflake_credentials = {
        "username": credentials.get("user"),
        "password": credentials.get("password") or credentials.get("passphrase", ""),
        "account": credentials.get("account"),
        "warehouse": "ML" if airflow_env == "prod" else "DEV",
        "role": "ML" if airflow_env == "prod" else "DEVELOPER",
        "private_key": credentials.get("private_key", ""),
        "private_key_path": credentials.get("private_key_file", ""),
    }

    return snowflake_credentials
