from datetime import datetime, timedelta

import pendulum
from airflow.models.baseoperator import chain
from airflow.providers.common.sql.sensors.sql import SqlSensor
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from dateutil import rrule
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.operators.dbt import DbtCoreOperator

from airflow import DAG

SOURCES = ["evaluations", "evaluation_scores", "disputes", "dispute_scores"]


def generate_dates(start_date, end_date):
    start_date = datetime.strptime(start_date, "%Y-%m-%d")
    end_date = datetime.strptime(end_date, "%Y-%m-%d")
    return [
        dt.strftime("%Y-%m-%d")
        for dt in list(rrule.rrule(rrule.DAILY, dtstart=start_date, until=end_date))
    ]


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 21),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "params": {
        "date_from": pendulum.today(tz="UTC").subtract(days=1).strftime("%Y-%m-%d"),
        "date_to": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "poke_interval": 3 * 60 * 60,  # every 3 hours
        "timeout": 25 * 60 * 60,  # 25 hours
        "stage": "raw.api.s3_import_getsentify",
        "force_load": False,
        "url": "s3://deel-data-import/getsentify/",
    },
    "user_defined_macros": {
        "generate_dates": generate_dates,
    },
    "concurrency": 1,
}


dag = DAG(
    dag_id=get_current_folder_name(),  # read_getsentify_s3
    schedule_interval="0 */3 * * *" if is_prod() else None,
    tags=["getsentify", "s3", "dbt", "external"],
    default_args=default_args,
    user_defined_macros={
        "generate_dates": generate_dates,
    },
    max_active_runs=1,
    concurrency=1,
    description="Loads getsentify data and create data models",
    catchup=False,
)

create_schema = SnowflakeOperator(
    task_id="create_schema",
    dag=dag,
    sql="sql/create_schema.sql",
    snowflake_conn_id="snowflake_load_conn",
)

transform = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build",
    dbt_command=f"dbt --use-experimental-parser build -s tag:getsentify {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

for source in SOURCES:
    load = SqlSensor(
        task_id=f"load_files_{source}",
        dag=dag,
        sql=f"sql/load_{source}.sql",
        conn_id="snowflake_load_conn",
        mode="reschedule",
        poke_interval=default_args["params"]["poke_interval"],
        timeout=default_args["params"]["timeout"],
        execution_timeout=timedelta(seconds=default_args["params"]["timeout"]),
    )

    chain(
        create_schema,
        load,
        transform,
    )
