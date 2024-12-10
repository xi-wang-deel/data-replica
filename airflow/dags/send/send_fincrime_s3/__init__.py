from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import exe_cmd, is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from airflow.exceptions import AirflowException
from airflow.models import Variable


TABLES_TO_EXPORT = {
    "fincrime_duplicate_profiles_delta": {
        "s3_path": "external_data/fincrime/fincrime_duplicate_profiles",
        "is_delta": True,
    },
    "fincrime_risk_scoring_client_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/profiles",
        "is_delta": False,
    },
    "fincrime_risk_scoring_contractor_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/profiles",
        "is_delta": False,
    },
    "fincrime_risk_scoring_eor_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/profiles",
        "is_delta": False,
    },
    "fincrime_monitoring_risk_scoring_signals_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/profiles",
        "is_delta": False,
    },
    "fincrime_risk_scoring_organization_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/organizations",
        "is_delta": False,
    },
    "fincrime_account_takeover_scoring_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/profiles/fincrime_account_takeover_scoring_full",
        "is_delta": False,
    },
    "fincrime_aml_scoring_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/profiles/fincrime_aml_scoring_full",
        "is_delta": False,
    },
    "fincrime_chargeback_scoring_full": {
        "s3_path": "external_data/fincrime/fincrime_risk_scores/profiles/fincrime_chargeback_scoring_full",
        "is_delta": False,
    },
    "s3_product_recs_v1": {
        "s3_path": "external_data/product_recommendations",
        "is_delta": False,
        "file_size": 5242880,
    },
    "rpt_payroll_forecast_full": {
        "s3_path": "external_data/payroll_forecast",
        "is_delta": False,
        "add_date_folder": True,  # adds a date folder to the s3 path (YYYYMMDD)
        "file_format": "json_format",
        "compression": "None",
    },
    "ic_forecast_model_output_daily_payout_full": {
        "s3_path": "external_data/ic_payout_forecast",
        "is_delta": False,
        "add_date_folder": True,  # adds a date folder to the s3 path (YYYYMMDD)
        "file_format": "json_format",
        "compression": "None",
    },
    "deel_rewards_popular_perks": {
        "s3_path": "external_data/deel_rewards",
        "is_delta": False,
        "add_date_folder": False,  # adds a date folder to the s3 path (YYYYMMDD)
        "file_format": "json_format",
        "compression": "None",
        "single_file": True,
    },
    # These are using a different schema than dbt_s3_unload
    "admin_panel_sales_crediting_arr": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_arr",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_bookings": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_bookings",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_new_logos": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_new_logos",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_bookings_live": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_bookings_live",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
    "admin_panel_sales_crediting_arr_live": {
        "s3_path": "external_data/admin_panel/admin_panel_sales_crediting_arr_live",
        "file_format": "csv_format",
        "schema": "dbt_deel_admin_panel",
    },
}

# TODO: Check possibility of sending file compressed. if so, create a new SF Stage.
# TODO: Group Delta models and non-delta models into 2 different tasks rather than executing on dbt run for each model.
#       or separate into different dags??


def extract_delta(
    start_date, end_date, table_name, file_size=10485760, single_file=False, **context
):
    """Runs the dbt model to build the daily extraction table and outputs unload to s3 query"""
    # imports inside the function according to AF's best practices
    import os
    import logging

    s3_path = TABLES_TO_EXPORT[table_name].get("s3_path")
    is_delta = TABLES_TO_EXPORT[table_name].get("is_delta")
    file_format = TABLES_TO_EXPORT[table_name].get("file_format", "csv_pipe_separated")
    schema = TABLES_TO_EXPORT[table_name].get("schema", "dbt_s3_unload")
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
    outbound_integrations_db = os.getenv("SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB")
    add_date_folder = TABLES_TO_EXPORT[table_name].get("add_date_folder", False)
    compression = TABLES_TO_EXPORT[table_name].get("compression", "NONE")
    logging.info(f"Extracting: {table_name}")
    logging.info(f"S3 PATH: {s3_path}")

    if is_delta:
        dbt_vars = (
            '{{ "start_date": "{start_date}", "end_date": "{end_date}" }}'.format(
                start_date=start_date, end_date=end_date
            )
        )
        dbt_cmd = f"dbt run --vars '{dbt_vars}' -m {table_name}"
        # TODO: When revamping this, remove that '.csv' at the end of the string.
        csv_file_name = f"{table_name}_{start_date.replace('-', '')}.csv"
    else:
        dbt_cmd = f"dbt run -s {table_name}"

        # Added this if because the command removes the file extension for Single file copies
        if single_file:
            csv_file_name = (
                f"{table_name}" + ".json" if file_format == "json_format" else ".csv"
            )
        else:
            csv_file_name = f"{table_name}"

    # max file size = 100 MB
    if add_date_folder:
        s3_path = f"{s3_path}/{start_date.replace('-', '')}"

    unload_sql = f"""
        USE SCHEMA {raw_db}.API;
        COPY INTO @S3_STAGE_LOOKER_EXPORTS/{s3_path}/{csv_file_name}
        from {outbound_integrations_db}.{schema}.{table_name}
        FILE_FORMAT = (FORMAT_NAME = '{file_format}'
                      {f'COMPRESSION = {compression}' if compression else ''} )
        OVERWRITE = TRUE
        SINGLE = {str(single_file).upper()}
        HEADER = {'TRUE' if 'csv' in file_format.lower() else 'FALSE'}
        max_file_size={file_size};
    """
    logging.info(f"DBT Command:  {dbt_cmd}")
    return_code, output = exe_cmd(dbt_cmd)
    logging.info(output)
    if return_code != 0:
        raise AirflowException(output)
    return unload_sql


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2023, 10, 25),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 0,
    "retry_delay": timedelta(minutes=1),
    "sla": timedelta(minutes=120),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # send_fincrime_s3
    schedule_interval="30 3 * * *" if is_prod() else None,  # every day at 3:30 UTC
    tags=["fincrime", "outbound", "extraction", "s3_dump", "daily"],
    default_args=default_args,
    description="Daily dag to unload",
    # sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
)


for table, configs in TABLES_TO_EXPORT.items():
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
            "file_size": configs.get("file_size", 10485760),
            "single_file": configs.get("single_file", False),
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
