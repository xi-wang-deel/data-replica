import datetime
from airflow import DAG
from datetime import timedelta
from airflow.utils.task_group import TaskGroup
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from deel_custom_packages.utils.slack_utils import slack_alert, send_task_failure_alert
from deel_custom_packages.utils.dbt_utils import DbtTaskGenerator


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
)

stripe_sensor = FivetranSensor(
    task_id="stripe_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="lukewarm_physiognomy",
    poke_interval=5,
    task_group=fivetran_group,
    dag=dag,
)

psp_tasks = DbtTaskGenerator(dag=dag, tag="psps")

stage_stripe >> stripe_sensor
psp_tasks.map_tasks(upstream=[stripe_sensor])
