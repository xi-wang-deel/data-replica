import datetime
from airflow import DAG
from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    "owner": "Panos",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 4, 13),
    "email": ["panayiotis.kattides@deel.com"],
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

ml_tasks = DbtTaskGenerator(dag=dag, tag="weekly")

ml_tasks.map_tasks()
