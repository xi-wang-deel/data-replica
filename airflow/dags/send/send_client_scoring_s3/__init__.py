from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
# from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from deel_custom_packages.operators.custom_snowflake_op import CustomSnowflakeOperator
from deel_custom_packages.utils.airflow_utils import exe_cmd
from deel_custom_packages.utils.slack_utils import slack_alert, slack_dbt_error
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.os_utils import get_current_folder_name
from airflow.exceptions import AirflowException
from airflow.models import Variable


TABLES_TO_EXPORT = {
    "client_scoring_monthly": {
        "s3_path": "external_data/creditscore/orgs_credit_scores",
        "is_delta": True,
    }
}

# TODO: re-think the approach to use airflow's task mapping.


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2023, 9, 1),
    "on_failure_callback": slack_alert,
    "retries": 0,
    "retry_delay": timedelta(minutes=1),
    "sla": timedelta(minutes=120),
}


def extract_delta(start_date, end_date, table_name, s3_path, is_delta):
    """Runs the dbt model to build the daily extraction table and outputs unload to s3 query"""
    # imports inside the function according to AF's best practices
    import os
    import logging

    logging.info(f"Extracting: {table_name}")
    logging.info(f"S3 PATH: {s3_path}")
    outbound_integrations_db = os.getenv("SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB")
    if is_delta:
        dbt_vars = (
            '{{ "start_date": "{start_date}", "end_date": "{end_date}" }}'.format(
                start_date=start_date, end_date=end_date
            )
        )
        dbt_cmd = f"dbt run --vars '{dbt_vars}' -m {table_name} {DBT_CONFIG}"
        csv_file_name = f"{table_name}_{start_date.replace('-','')}.csv"
    else:
        dbt_cmd = f"dbt run -s {table_name} {DBT_CONFIG}"
        csv_file_name = f"{table_name}"

    # max file size = 100 MB
    raw_db = "RAW" if Variable.get("is_prod") == "true" else "DEV_RAW"
    unload_sql = f"""
        USE SCHEMA {raw_db}.API;
        COPY INTO @S3_STAGE_LOOKER_EXPORTS/{s3_path}/{csv_file_name}
        from {outbound_integrations_db}.dbt_s3_unload.{table_name}
        FILE_FORMAT = (FORMAT_NAME ='csv_pipe_separated' )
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


with DAG(
    dag_id=get_current_folder_name(),  # send_client_scoring_s3
    schedule_interval="30 3 1 * *",  # on the 1st day of the month at 3:30 UTC
    tags=["extraction", "s3_dump", "monthly", "outbound_integrations"],
    default_args=default_args,
    description="Monthly dag to unload data to s3",
    # sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
) as dag:
    for table, configs in TABLES_TO_EXPORT.items():
        extract_task_id = f"Extract_{table}"
        extract_delta_table = PythonOperator(
            task_id=extract_task_id,
            python_callable=extract_delta,
            provide_context=True,
            op_kwargs={
                "start_date": "{{ data_interval_start | ds }}",
                "end_date": "{{ data_interval_end | ds }}",
                "table_name": table,
                "s3_path": configs["s3_path"],
                "is_delta": configs["is_delta"],
            },
            on_failure_callback=slack_dbt_error,
        )

        # unload_to_s3 = SnowflakeOperator(
        #     task_id=f"unload_{table}_to_s3",
        #     sql=f"{{{{ti.xcom_pull('{extract_task_id}')}}}}",
        #     snowflake_conn_id="snowflake_load_conn",
        #     database="RAW" if Variable.get("is_prod") == "true" else "DEV_RAW",
        #     schema="API",
        #     execution_timeout=timedelta(minutes=60),
        # )

        unload_to_s3 = CustomSnowflakeOperator(
            task_id=f"unload_{table}_to_s3",
            script_type="xcom",
            sql=extract_task_id,
            execution_timeout=timedelta(minutes=60),
        )

        extract_delta_table >> unload_to_s3
