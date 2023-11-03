import datetime
from airflow import DAG
from datetime import timedelta
from airflow.operators.bash import BashOperator
from fivetran_provider_async.operators import FivetranOperator
from fivetran_provider_async.sensors import FivetranSensor
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG

from deel_custom_packages.utils.slack_utils import slack_alert, slack_miss_sla

"""
Push SendGrid data to Snowflake and build mailing list for marketing
"""

sendgrid_id = "hyoid_loosening"

default_args = {
    "owner": "Mat",
    "depends_on_past": True,
    "wait_for_downstream": False,
    "max_active_runs": 1,
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2021, 8, 10),
    "sla": datetime.timedelta(minutes=90),
}

dag = DAG(
    dag_id="mailing_tool",
    default_args=default_args,
    schedule_interval="30 3-19/12 * * *",
    tags=["marketing", "fivetran"],
    description="Push SendGrid data to Snowflake and build mailing list for marketing",
    sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
)

stage_sendgrid = FivetranOperator(
    task_id="Stage_Sendgid",
    fivetran_conn_id="fivetran_conn",
    connector_id=sendgrid_id,
    execution_timeout=timedelta(minutes=60),
    dag=dag,
    deferrable=False,
)

sendgrid_sensor = FivetranSensor(
    task_id="Sendgrid_Sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id=sendgrid_id,
    execution_timeout=timedelta(minutes=60),
    poke_interval=5,
    dag=dag,
    deferrable=False,
)

tags = "mailing"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
    f"--no-write-json build -s tag:{tags} {DBT_CONFIG}",
)

stage_sendgrid >> sendgrid_sensor >> dbt_build
