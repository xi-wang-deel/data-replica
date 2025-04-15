import datetime
import logging

from airflow import DAG
from datetime import timedelta
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from airflow.utils.trigger_rule import TriggerRule
from airflow.decorators import task
from dag_owners.owners import get_owner
from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.dbt_utils import (
    DBT_CONFIG,
    download_latest_manifest,
    dbt_post_execution_callback,
)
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
}

# Week day must be added in the ISO format (1-Monday and 7-Sunday)
source_skip_days = {"hubspot": [6]}

logger = logging.getLogger("airflow.task")

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_attribution_model
    default_args=default_args,
    # to ensure Salesforce models run before the midnight DAG
    schedule_interval="30 2,5,8,11,14,17,20 * * *",
    tags=["sales", "fivetran", "dbt"],
    description="Load and transform sales data",
    sla_miss_callback=slack.send_miss_sla,
    catchup=False,
)

start_task = DummyOperator(task_id="start_task", dag=dag)
end_task = DummyOperator(task_id="end_task", dag=dag)

download_manifest = PythonOperator(
    dag=dag,
    task_id="download_manifest",
    provide_context=True,
    python_callable=download_latest_manifest,
)

dbt_build_attribution = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build_attribution",
    dbt_command=f"dbt --use-experimental-parser build -s tag:attribution_model {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback,
)

dbt_build_linkedin = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build_linkedin",
    dbt_command=f"dbt --use-experimental-parser build -s tag:linkedin {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback,
)

for source, conn_id in fivetran_ids.items():

    @task.short_circuit(
        task_id=f"skip_fivetran_{source}_today", ignore_downstream_trigger_rules=False
    )
    def skip_fivetran_today(fivetran_source):
        current_date = datetime.datetime.utcnow()
        current_weekday_name = current_date.strftime("%A")
        current_weekday = current_date.isoweekday()

        should_skip = (
            fivetran_source in source_skip_days.keys()
            and current_weekday in source_skip_days[fivetran_source]
        )

        if should_skip:
            logger.info(
                f"The Fivetran Sync for {fivetran_source} is expected to be skipped on {current_weekday_name}s"
            )

        return not should_skip

    call_fivetran = CustomFivetranOperator(
        task_id=f"call_{source}",
        fivetran_conn_id="fivetran_conn",
        connector_id=conn_id,
        execution_timeout=timedelta(minutes=90),
        dag=dag,
        on_failure_callback=slack.send_task_failure_alert,
        deferrable=False,
    )

    dbt_build = DbtCoreOperator(
        dag=dag,
        task_id=f"{source}_dbt_build",
        execution_timeout=timedelta(minutes=90),
        dbt_command=f"dbt --use-experimental-parser build -s tag:{source} {DBT_CONFIG}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback,
        trigger_rule=TriggerRule.NONE_FAILED,
    )

    start_task >> download_manifest

    if source in source_skip_days.keys():
        (
            download_manifest
            >> skip_fivetran_today(fivetran_source=source)
            >> call_fivetran
        )
    else:
        download_manifest >> call_fivetran

    call_fivetran >> dbt_build >> dbt_build_attribution >> end_task

(
    start_task
    >> download_manifest
    >> dbt_build_linkedin
    >> dbt_build_attribution
    >> end_task
)
