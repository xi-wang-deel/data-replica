import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator

from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.slack_utils import slack


default_args = {
    "owner": "Piotr",
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 8, 11),
    "email": ["piotr@letsdeel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    "seed_csv_to_snowflake",
    schedule_interval=None,
    tags=["manual", "csv"],
    default_args=default_args,
    description="Loads all csv files from data folder into snowflake",
    catchup=False,
)

dbt_seed = BashOperator(
    task_id="dbt_seed", bash_command=f"dbt seed --full-refresh {DBT_CONFIG}", dag=dag
)

tags = "seed"

seed_tasks = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
    f"--no-write-json build -s tag:{tags} {DBT_CONFIG}",
)
