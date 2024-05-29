import datetime
from airflow import DAG
from datetime import timedelta
from airflow.operators.bash import BashOperator
from fivetran_provider_async.operators import FivetranOperator

from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_task_failure_alert,
    send_dbt_failure_alert,
)
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name


default_args = {
    "owner": "Anthony",
    "depends_on_past": False,
    "start_date": datetime.datetime(2022, 2, 9),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_psps
    schedule_interval="0 */6 * * *",
    tags=["psps"],
    default_args=default_args,
    description="PSPs: stripe",
    catchup=False,
)


stage_stripe = FivetranOperator(
    task_id="stage_stripe",
    fivetran_conn_id="fivetran_conn",
    connector_id="lukewarm_physiognomy",
    dag=dag,
    on_failure_callback=send_task_failure_alert,
    deferrable=False,
)

tags = "psps"

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser build -s tag:{tags} {DBT_CONFIG}",
    on_failure_callback=send_dbt_failure_alert,
)

stage_stripe >> dbt_build
