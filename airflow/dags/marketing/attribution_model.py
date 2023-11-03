import datetime
from airflow import DAG
from datetime import timedelta
from fivetran_provider_async.operators import FivetranOperator
from airflow.operators.bash import BashOperator
from fivetran_provider_async.sensors import FivetranSensor

from deel_custom_packages.operators.sql_test import SQLTestOperator
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.slack_utils import slack_alert, slack_miss_sla

default_args = {
    "owner": "Mat",
    "depends_on_past": False,
    "on_failure_callback": slack_alert,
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
    dag_id="attribution_model",
    default_args=default_args,
    schedule_interval="0 4-20/12 * * *",
    tags=["sales", "fivetran", "dbt"],
    description="Load and transform sales data",
    sla_miss_callback=slack_miss_sla,
    catchup=False,
)

attribution_tests = SQLTestOperator(
    dag=dag, task_id="attribution_tests", test_folders="attribution"
)

dbt_build_attribution = BashOperator(
    dag=dag,
    task_id="dbt_build_attribution",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:attribution_model {DBT_CONFIG}",
)

dbt_build_linkedin = BashOperator(
    dag=dag,
    task_id="dbt_build_linkedin",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:linkedin {DBT_CONFIG}",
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
    snr = FivetranSensor(
        task_id=f"{source}_sensor",
        fivetran_conn_id="fivetran_conn",
        execution_timeout=timedelta(minutes=240),
        connector_id=conn_id,
        poke_interval=5,
        dag=dag,
        deferrable=False,
    )
    dbt_build = BashOperator(
        dag=dag,
        task_id=f"{source}_dbt_build",
        execution_timeout=timedelta(minutes=90),
        bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:{source} {DBT_CONFIG}",
    )
    opt >> snr >> dbt_build >> dbt_build_attribution

dbt_build_linkedin >> dbt_build_attribution >> attribution_tests
