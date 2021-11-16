import datetime
from airflow import DAG

from dbt_utils import DbtTaskGenerator
from slack_utils import slack_alert


default_args = {
    'owner':'Tasos',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021, 10, 12),
    "email": ["tasos.valtinos@letsdeel.com"],
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': datetime.timedelta(minutes=5),
}

dag = DAG(
    dag_id='product_heap',
    schedule_interval="0 3 * * *",
    tags=["product", "heap"],
    default_args=default_args,
    description='Heap aggregations, incremental load',
    catchup=False,
)

product_tasks = DbtTaskGenerator(dag=dag, tag='heap')
product_tasks.map_tasks()
