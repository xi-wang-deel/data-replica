from datetime import datetime, timedelta

from dag_owners.owners import get_owner

from deel_custom_packages.utils.slack_utils import slack

from airflow.models.connection import Connection
from airflow.models.variable import Variable


dag_default_args = {
    "owner": get_owner("data_platform"),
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

    snowflake_connection = Connection.get_connection_from_secrets("snowflake_conn")
    snowflake_connection_extras = snowflake_connection.extra_dejson

    snowflake_credentials = {
        "username": snowflake_connection.login,
        "password": snowflake_connection.password,
        "account": f"{snowflake_connection_extras['account']}.{snowflake_connection_extras['region']}",
        "warehouse": "DEV",  # A temporary role due to the current target of connection.
        "role": "DEVELOPER"  # A temporary role due to the current target of connection.
    }

    if Variable.get("is_prod", "false") != "true":
        snowflake_credentials.update(
            {
                "private_key_path": snowflake_connection_extras["private_key_file"],
            }
        )

    return snowflake_credentials
