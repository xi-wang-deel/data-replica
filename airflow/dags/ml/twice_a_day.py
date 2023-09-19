import datetime
from airflow import DAG
from deel_custom_packages.utils.dbt_utils import DbtTaskGenerator
from deel_custom_packages.utils.slack_utils import slack_alert


default_args = {
    "owner": "Anthony",
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 4, 13),
    "email": ["anthony@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="twice_a_day",
    schedule_interval="0 */12 * * *",
    tags=["twice_a_day"],
    default_args=default_args,
    description="DAG for runs every 12 hours",
    catchup=False,
)

ml_tasks = DbtTaskGenerator(dag=dag, tag="twice_a_day")

ml_tasks.map_tasks()
