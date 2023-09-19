import datetime
from airflow import DAG

from deel_custom_packages.utils.dbt_utils import DbtTaskGenerator
from deel_custom_packages.utils.slack_utils import slack_alert


default_args = {
    "owner": "Bilal",
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 9, 9),
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id="adhoc_dbt_models",
    schedule_interval=None,
    tags=["manual", "adhoc"],
    default_args=default_args,
    description="Adhoc tag dbt models, manual executions only",
    catchup=False,
)

adhoc_tasks = DbtTaskGenerator(dag=dag, tag="adhoc")

adhoc_tasks.map_tasks()
