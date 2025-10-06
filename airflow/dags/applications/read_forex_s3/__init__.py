import os
import json
from datetime import datetime

from airflow import DAG
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.aws_utils import S3Interface
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.airflow_utils import is_prod


def main():
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    s3 = S3Interface("api-prod.letsdeel.com")
    fx = s3.read("forex", "USD.json")
    fx = json.loads(fx)

    last_date = get_last_date(raw_db)
    if datetime.strptime(fx["timestamp"], "%Y-%m-%dT%H:%M:%S.%fZ") <= last_date:
        return "No new records to process"

    records = [
        (fx["timestamp"], fx["base"], to_cur, val)
        for to_cur, val in fx["rates"].items()
        if val is not None
    ]

    return load_records(raw_db, records)


def get_last_date(raw_db: str) -> datetime:
    con = snowflake_connection()
    qry = f"select max(conversion_date)::text from {raw_db}.api.forex_rates"
    try:
        val = con.cursor().execute(qry).fetchone()
    finally:
        con.close()

    return datetime.strptime(val[0], "%Y-%m-%d %H:%M:%S.%f Z")


def load_records(raw_db: str, records: list):
    con = snowflake_connection()
    query = f"""
        insert into {raw_db}.api.forex_rates (conversion_date,
        from_currency,
        to_currency,
        rate)
        values (%s, %s, %s, %s)
    """
    try:
        con.cursor().executemany(query, records)
    finally:
        con.close()

    return "Loaded {} records into {}.api.forex_rates".format(len(records), raw_db)


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2021, 10, 4),
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # read_forex_s3
    schedule_interval="*/10 * * * *" if is_prod() else None,
    tags=["api", "forex"],
    default_args=default_args,
    description="Load forex rates from fixer.io",
    catchup=False,
    max_active_runs=1,
)

PythonOperator(task_id="get_rates", dag=dag, python_callable=main)
