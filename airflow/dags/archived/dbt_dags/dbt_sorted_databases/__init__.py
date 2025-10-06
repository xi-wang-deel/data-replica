import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG


default_args = {
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 3, 13),
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_sorted_databases
    schedule_interval="0 */2 * * *",
    tags=["bi-hourly"],
    default_args=default_args,
    description="Bi-Hourly fivetran sync and dbt build for sorted db",
    catchup=False,
)

fivetran_trigger = CustomFivetranOperator(
    task_id="fivetran_trigger",
    fivetran_conn_id="fivetran_conn",
    connector_id="misapprehension_decorated",  # sorted
    execution_timeout=datetime.timedelta(minutes=30),
    dag=dag,
    retries=3,
    retry_delay=datetime.timedelta(minutes=30),
    on_failure_callback=slack.send_task_failure_alert,
    deferrable=False,
)


dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:sorted {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

fivetran_trigger >> dbt_build
