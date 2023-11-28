import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.slack_utils import slack_alert, send_dbt_failure_alert


default_args = {
    "owner": "Trevor",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 8, 13),
    "email": ["trevor.pahigian@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="weekly",
    schedule_interval="0 0 * * 0",
    tags=["weekly"],
    default_args=default_args,
    description="DAG for runs once a week",
    catchup=False,
)

dbt_build_weekly = BashOperator(
    dag=dag,
    task_id="dbt_build_weekly",
    bash_command=f"dbt --use-experimental-parser build -s tag:weekly {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

project_evaluator_weekly = BashOperator(
    dag=dag,
    task_id="build_dbt_project_evaluator",
    bash_command=f"dbt --use-experimental-parser build -s package:dbt_project_evaluator {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)
