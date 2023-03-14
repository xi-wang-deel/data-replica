import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor
from airflow.utils.task_group import TaskGroup


from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG


default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 12, 19),
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="midnight",
    schedule_interval="0 3 * * *",
    tags=["daily"],
    default_args=default_args,
    description="Prepare data for integration with external tools",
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

    load_check = BashOperator(
        dag=dag,
        task_id="fivetran_load_check",
        execution_timeout=datetime.timedelta(minutes=30),
        bash_command=f"dbt --use-experimental-parser --no-write-json test -m fivetran_load_daily {DBT_CONFIG}",
        retries=3,
        retry_delay=datetime.timedelta(minutes=30),
    )

    fivetran_trigger >> fivetran_sensor >> load_check


dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:daily {DBT_CONFIG}",
)

sorted_dbs_group >> dbt_build
