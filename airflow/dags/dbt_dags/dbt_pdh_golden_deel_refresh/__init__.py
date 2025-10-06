import datetime
from airflow import DAG
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import download_latest_manifest, dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.airflow_utils import DatasetEnum

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2025, 1, 20),
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}


dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_pdh_golden_deel_refresh
    schedule_interval="0 6 * * *",  # 6:00 AM UTC
    tags=["product_data_hub", "golden_deel"],
    default_args=default_args,
    description="Refresh source data models used for Product Data Hub and Golden Deel",
    catchup=False
)

start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag)

download_manifest = PythonOperator(
    dag=dag,
    task_id="download_manifest",
    provide_context=True,
    python_callable=download_latest_manifest,
)

dbt_build = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build",
    dbt_command="dbt --use-experimental-parser build -s tag:product_data_hub tag:golden_deel",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback,
    outlets=[DatasetEnum.DBT_PDH_GOLDEN_DEEL_REFRESH__DBT_BUILD.value]
)

start_task >> download_manifest >> dbt_build >> end_task
