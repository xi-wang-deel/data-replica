import datetime
from airflow import DAG
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest, dbt_post_execution_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.dbt import DbtCoreOperator


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 12, 19),
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_ddd_source_refresh
    schedule_interval=(
        "0 1-23/2 * * 1-5"
        if datetime.datetime.utcnow().isoweekday() not in (6, 7)
        else "0 1-23/4 * * 6-7"
    ),
    tags=["ddd_source", "ddd_subset", "ddd_secure"],
    default_args=default_args,
    description="Refresh source data models used for Customer Analytics (DDD)",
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
    dbt_command=f"dbt --use-experimental-parser build -s tag:ddd_source tag:ddd_subset {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

start_task >> download_manifest >> dbt_build >> end_task
