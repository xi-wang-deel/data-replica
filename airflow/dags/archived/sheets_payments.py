import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from datetime import timedelta
from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from fivetran_provider_async.sensors import FivetranSensor

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    "owner": "Anthony",
    "depends_on_past": False,
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2021, 10, 27),
}

dag = DAG(
    dag_id="google_sheets_payments",
    default_args=default_args,
    schedule_interval="30 */6 * * *",
    tags=["sheets_payments", "fivetran"],
    description="Load raw data and run related dbt models",
    catchup=False,
)

load_group = TaskGroup(group_id="Fivetran", dag=dag)

# RFIs

stage_payment_rfis = CustomFivetranOperator(
    task_id="stage_Payment_RFIs",
    fivetran_conn_id="fivetran_conn",
    connector_id="mustard_automobile",
    task_group=load_group,
    dag=dag,
    deferrable=False,
)

payment_rfis_sensor = FivetranSensor(
    task_id="Payment_RFIs_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="mustard_automobile",
    poke_interval=5,
    task_group=load_group,
    dag=dag,
    deferrable=False,
)

stage_payment_rfis >> payment_rfis_sensor

payments_tasks = DbtTaskGenerator(dag=dag, tag="sheets_payments")
payments_tasks.map_tasks(upstream=payment_rfis_sensor)
