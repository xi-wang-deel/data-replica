import logging
from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow_utils import exe_cmd
from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG
from airflow.exceptions import AirflowException
from airflow.models import Variable


TABLES_TO_EXPORT = {
    "fincrime_duplicate_profiles_delta": "external_data/fincrime/fincrime_duplicate_profiles",
    # "amplitude_personalization_delta": "external_data/amplitude_events/amplitude_personalization",
}

# TODO: Check possibility of sending file compressed. if so, create a new SF Stage.


def extract_delta(start_date, end_date, table_name, s3_path):
    """Runs the dbt model to build the daily extraction table and outputs unload to s3 query"""
    logging.info(f"Extracting: {table_name}")
    logging.info(f"S3 PATH: {s3_path}")
    outbound_integrations_db = "outbound_integrations"
    if Variable.get("is_prod") == "false":
        outbound_integrations_db = "dev_outbound_integrations"
    dbt_vars = '{{ "start_date": "{start_date}", "end_date": "{end_date}" }}'.format(
        start_date=start_date, end_date=end_date
    )
    dbt_cmd = f"dbt run --vars '{dbt_vars}' -m {table_name} {DBT_CONFIG}"
    csv_file_name = f"{table_name}_{start_date.replace('-','')}.csv"

    # max file size = 100 MB
    unload_sql = f"""
        COPY INTO @S3_STAGE_LOOKER_EXPORTS/{s3_path}/{csv_file_name}
        from {outbound_integrations_db}.dbt_s3_unload.{table_name}
        FILE_FORMAT = (FORMAT_NAME ='csv_pipe_separated' )
        SINGLE=true
        OVERWRITE = TRUE
        HEADER=TRUE
        max_file_size=104857600;
    """
    logging.info(f"DBT Command:  {dbt_cmd}")
    return_code, output = exe_cmd(dbt_cmd)
    logging.info(output)
    if return_code != 0:
        raise AirflowException(output)
    return unload_sql


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2023, 6, 29),
    "on_failure_callback": slack_alert,
    "retries": 0,
    "retry_delay": timedelta(minutes=1),
    "sla": timedelta(minutes=120),
}

dag = DAG(
    dag_id="s3_unload_daily",
    schedule_interval="30 1 * * *",  # every day at 1:30 UTC
    tags=["fincrime", "extraction", "s3_dump", "daily"],
    default_args=default_args,
    description="Daily dag to unload",
    # sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=True,
)


for table, s3_path in TABLES_TO_EXPORT.items():

    extract_task_id = f"Extract_{table}"
    extract_delta_table = PythonOperator(
        dag=dag,
        task_id=extract_task_id,
        python_callable=extract_delta,
        provide_context=True,
        op_kwargs={
            "start_date": "{{ data_interval_start | ds }}",
            "end_date": "{{ data_interval_end | ds }}",
            "table_name": table,
            "s3_path": s3_path,
        },
    )

    unload_to_s3 = SnowflakeOperator(
        dag=dag,
        task_id=f"unload_{table}_to_s3",
        sql=f"{{{{ti.xcom_pull('{extract_task_id}')}}}}",
        snowflake_conn_id="snowflake_load_conn",
        database="RAW" if Variable.get("is_prod") == "true" else "DEV_RAW",
        schema="API",
        execution_timeout=timedelta(minutes=60),
    )

    extract_delta_table >> unload_to_s3
