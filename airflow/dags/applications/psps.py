import datetime
from airflow import DAG
from datetime import timedelta
from airflow.operators.bash import BashOperator
from airflow.utils.task_group import TaskGroup
from fivetran_provider_async.operators import FivetranOperator
from fivetran_provider_async.sensors import FivetranSensor

from deel_custom_packages.utils.slack_utils import slack_alert, send_task_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG


default_args = {
    "owner": "Anthony",
    "depends_on_past": False,
    "start_date": datetime.datetime(2022, 2, 9),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id="psps",
    schedule_interval="0 */6 * * *",
    tags=["psps"],
    default_args=default_args,
    description="PSPs: stripe",
    catchup=False,
)

fivetran_group = TaskGroup(group_id="fivetran", dag=dag)

stage_stripe = FivetranOperator(
    task_id="stage_stripe",
    fivetran_conn_id="fivetran_conn",
    connector_id="lukewarm_physiognomy",
    task_group=fivetran_group,
    dag=dag,
    on_failure_callback=send_task_failure_alert,
    deferrable=False,
)

stripe_sensor = FivetranSensor(
    task_id="stripe_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="lukewarm_physiognomy",
    poke_interval=5,
    task_group=fivetran_group,
    dag=dag,
    deferrable=False,
)

tags = "psps"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
    f"--no-write-json build -s tag:{tags} {DBT_CONFIG}",
)

stage_stripe >> stripe_sensor >> dbt_build
