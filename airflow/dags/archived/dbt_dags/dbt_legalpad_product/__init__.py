import datetime
from airflow import DAG
from datetime import timedelta
from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest, dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.operators.dbt import DbtCoreOperator


default_args = {
    "owner": get_owner("deelhr_engage_onboarding"),
    "depends_on_past": False,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2022, 12, 5),
    "max_active_runs": 1,
    "sla": datetime.timedelta(minutes=50),
}

fivetran_ids = {
    "product_postgres_lp": "sierra_valiant",
}


dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_legalpad_product
    default_args=default_args,
    schedule_interval="0 0 * * *",
    tags=["legalpad_product", "fivetran", "dbt"],
    description="Load and transform Legalpad product data",
    sla_miss_callback=slack.send_miss_sla,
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

dbt_build_legalpad_product = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build_legalpad_product",
    dbt_command=f"dbt --use-experimental-parser build -s tag:legalpad_product {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

for source, conn_id in fivetran_ids.items():
    opt = CustomFivetranOperator(
        task_id=f"call_{source}",
        fivetran_conn_id="fivetran_conn",
        connector_id=conn_id,
        execution_timeout=timedelta(minutes=90),
        dag=dag,
        deferrable=False,
        on_failure_callback=slack.send_task_failure_alert,
    )

    dbt_build = DbtCoreOperator(
        dag=dag,
        task_id=f"{source}_dbt_build",
        execution_timeout=timedelta(minutes=90),
        dbt_command=f"dbt --use-experimental-parser build -s tag:{source} {DBT_CONFIG}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback
    )
    start_task >> download_manifest >> opt >> dbt_build >> dbt_build_legalpad_product >> end_task

# dbt_build_legalpad >> legalpad_tests
