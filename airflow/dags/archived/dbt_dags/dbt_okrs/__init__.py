import datetime
from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import timedelta
from deel_custom_packages.operators.fivetran import CustomFivetranOperator

from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack


default_args = {
    "owner": "Leo",
    "depends_on_past": False,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2021, 10, 21),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_okrs
    default_args=default_args,
    schedule_interval="30 */6 * * *",
    tags=["OKRs", "fivetran"],
    description="Load raw data and run related dbt models",
    catchup=False,
)

stage_kpis = CustomFivetranOperator(
    task_id="stage_KPIs",
    fivetran_conn_id="fivetran_conn",
    connector_id="doth_engraver",
    dag=dag,
    deferrable=False,
)

tags = "okr"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

stage_kpis >> dbt_build
