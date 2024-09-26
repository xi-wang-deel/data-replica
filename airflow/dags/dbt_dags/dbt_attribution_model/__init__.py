import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider_async.operators import FivetranOperator
from airflow.operators.bash import BashOperator
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2021, 8, 10),
    "max_active_runs": 1,
    "sla": datetime.timedelta(minutes=50),
}

fivetran_ids = {
    "salesforce": "fairer_aviation",
    "google": "subdivision_configuration",
    # 'linkedin': 'sandworm_swab',
    "facebook": "accompaniment_reversible",
    "bing": "unsoiled_luckily",
    "twitter": "helper_humorous",
    "hubspot": "wildcard_worshipping",
}


dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_attribution_model
    default_args=default_args,
    schedule_interval="0 4-20/12 * * *",
    tags=["sales", "fivetran", "dbt"],
    description="Load and transform sales data",
    sla_miss_callback=slack.send_miss_sla,
    catchup=False,
)

start_task = DummyOperator(task_id='start_task', dag=dag)
end_task = DummyOperator(task_id='end_task', dag=dag)

download_manifest = PythonOperator(
    dag=dag,
    task_id="download_manifest",
    provide_context=True,
    python_callable=download_latest_manifest,
)

dbt_build_attribution = BashOperator(
    dag=dag,
    task_id="dbt_build_attribution",
    bash_command=f"dbt --use-experimental-parser build -s tag:attribution_model {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

dbt_build_linkedin = BashOperator(
    dag=dag,
    task_id="dbt_build_linkedin",
    bash_command=f"dbt --use-experimental-parser build -s tag:linkedin {DBT_CONFIG}",
    on_failure_callback=slack.send_dbt_failure_alert,
)

for source, conn_id in fivetran_ids.items():
    opt = FivetranOperator(
        task_id=f"call_{source}",
        fivetran_conn_id="fivetran_conn",
        connector_id=conn_id,
        execution_timeout=timedelta(minutes=90),
        dag=dag,
        on_failure_callback=slack.send_task_failure_alert,
        deferrable=False,
    )

    dbt_build = BashOperator(
        dag=dag,
        task_id=f"{source}_dbt_build",
        execution_timeout=timedelta(minutes=90),
        bash_command=f"dbt --use-experimental-parser build -s tag:{source} {DBT_CONFIG}",
        on_failure_callback=slack.send_dbt_failure_alert,
    )
    start_task >> download_manifest >> opt >> dbt_build >> dbt_build_attribution >> end_task

start_task >> download_manifest >> dbt_build_linkedin >> dbt_build_attribution >> end_task
