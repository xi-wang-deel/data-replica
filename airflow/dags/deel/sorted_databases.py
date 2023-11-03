import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from airflow.utils.task_group import TaskGroup
from deel_custom_packages.utils.slack_utils import slack_alert, send_task_failure_alert
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG


default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 3, 13),
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="sorted_databases",
    schedule_interval="0 2 * * *",
    tags=["daily"],
    default_args=default_args,
    description="Daily fivetran sync and dbt build for sorted db",
    catchup=False,
)

with TaskGroup(group_id="sorted_db_sync", dag=dag) as sorted_dbs_group:
    fivetran_trigger = FivetranOperator(
        task_id="fivetran_trigger",
        fivetran_conn_id="fivetran_conn",
        connector_id="misapprehension_decorated",  # sorted
        execution_timeout=datetime.timedelta(minutes=15),
        dag=dag,
        retries=3,
        retry_delay=datetime.timedelta(minutes=30),
        on_failure_callback=send_task_failure_alert,
    )

    fivetran_sensor = FivetranSensor(
        task_id="fivetran_sensor",
        fivetran_conn_id="fivetran_conn",
        connector_id="misapprehension_decorated",
        poke_interval=5,
        execution_timeout=datetime.timedelta(minutes=30),
        dag=dag,
        timeout=60 * 60,
        retries=3,
        retry_delay=datetime.timedelta(minutes=30),
    )

    fivetran_log_trigger = FivetranOperator(
        task_id="fivetran_log_trigger",
        fivetran_conn_id="fivetran_conn",
        connector_id="standstill_excepting",  # sorted
        execution_timeout=datetime.timedelta(minutes=15),
        dag=dag,
        retries=3,
        retry_delay=datetime.timedelta(minutes=30),
        on_failure_callback=send_task_failure_alert,
    )

    fivetran_log_sensor = FivetranSensor(
        task_id="fivetran_log_sensor",
        fivetran_conn_id="fivetran_conn",
        connector_id="standstill_excepting",
        poke_interval=5,
        execution_timeout=datetime.timedelta(minutes=15),
        dag=dag,
        timeout=60 * 60,
        retries=3,
        retry_delay=datetime.timedelta(minutes=30),
    )

    load_check = BashOperator(
        dag=dag,
        task_id="fivetran_load_check",
        execution_timeout=datetime.timedelta(minutes=30),
        bash_command=(
            f"dbt --use-experimental-parser --no-write-json test -m fivetran_load {DBT_CONFIG} "
            f"--vars 'connector_name: sorted'"
        ),
    )

    (
        fivetran_trigger
        >> fivetran_sensor
        >> fivetran_log_trigger
        >> fivetran_log_sensor
        >> load_check
    )

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:sorted {DBT_CONFIG}",
)

sorted_dbs_group >> dbt_build
