import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider_async.operators import FivetranOperator
from airflow.operators.bash import BashOperator
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator

from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    slack_miss_sla,
    send_dbt_failure_alert,
)

default_args = {
    "owner": "Elijah",
    "depends_on_past": False,
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2022, 12, 5),
    "max_active_runs": 1,
    "sla": datetime.timedelta(minutes=50),
}

fivetran_ids = {
    "salesforce_lp": "unframed_conformity",
    "google_analytics_lp": "funny_anthropologists",
    "hubspot_lp": "infidelity_causeway",
}


dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_legalpad_models
    default_args=default_args,
    schedule_interval="0 */4 * * *",
    tags=["legalpad", "fivetran", "dbt"],
    description="Load and transform Legalpad data",
    sla_miss_callback=slack_miss_sla,
    catchup=False,
)

# legalpad_tests = SQLTestOperator(
#     dag=dag,
#     task_id='legalpad_tests',
#     test_folders='legalpad'
#                  """Need to add tests sub-directory?"""
# )

start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag)

download_manifest = PythonOperator(
    dag=dag,
    task_id="download_manifest",
    provide_context=True,
    python_callable=download_latest_manifest,
)

dbt_build_legalpad = BashOperator(
    dag=dag,
    task_id="dbt_build_legalpad",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:legalpad {DBT_CONFIG}",
)

for source, conn_id in fivetran_ids.items():
    opt = FivetranOperator(
        task_id=f"call_{source}",
        fivetran_conn_id="fivetran_conn",
        connector_id=conn_id,
        execution_timeout=timedelta(minutes=90),
        dag=dag,
        deferrable=False,
    )

    dbt_build = BashOperator(
        dag=dag,
        task_id=f"{source}_dbt_build",
        execution_timeout=timedelta(minutes=90),
        bash_command=f"dbt --use-experimental-parser build -s tag:{source} {DBT_CONFIG}",
        on_failure_callback=send_dbt_failure_alert,
    )
    start_task >> download_manifest >> opt >> dbt_build >> dbt_build_legalpad >> end_task

# dbt_build_legalpad >> legalpad_tests
