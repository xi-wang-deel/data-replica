import os
import logging
from airflow.exceptions import AirflowException
from airflow.providers.amazon.aws.operators.s3 import (
    S3DeleteObjectsOperator,
    S3ListOperator,
)
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.airflow_utils import exe_cmd

log = logging.getLogger("airflow.task")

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
    # "rpt_payroll_forecast_full": {
    #     "s3_path": "external_data/payroll_forecast",
    #     "is_delta": False,
    #     "add_date_folder": True,  # adds a date folder to the s3 path (YYYYMMDD)
    #     "file_format": "json_format",
    #     "compression": "None",
    # },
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
    "rpt_client_payment_prefunding_limit_forecast_full": {
        "s3_path": "external_data/client_payment_prefunding_limit_forecast_full",
        "is_delta": False,
        "add_date_folder": True,  # adds a date folder to the s3 path (YYYYMMDD)
        "file_format": "json_format",
        "compression": "None",
    },
    "admin_panel_sales_crediting_partner_hub": {
        "s3_path": "external_data/deel_partner_hub/admin_panel_sales_crediting_partner_hub",
        "is_delta": False,
        "add_date_folder": False,  # adds a date folder to the s3 path (YYYYMMDD)
        "file_format": "csv_pipe_separated",
        "compression": "None",
        "schema": "dbt_deel_partner_hub",
    },
    "rpt_organizations_without_custom_redlines_access": {
        "s3_path": "external_data/organizations_without_custom_redlines_access",
        "is_delta": False,
        "add_date_folder": False,  # adds a date folder to the s3 path (YYYYMMDD)
        "file_format": "csv_pipe_separated",
        "compression": "None",
        "single_file": True,
    },
    "amplitude_homepage_user_actions": {
        "s3_path": "external_data/amplitude_events/amplitude_homepage_user_actions",
        "is_delta": False,
        "add_date_folder": False,
        "file_format": "json_format",
        "compression": "None",
    },
    "safeguardpay_deelers_information": {
        "s3_path": "external_data/safeguardpay_domo/safeguardpay_deelers_information",
        "is_delta": False,
        "add_date_folder": False,  # adds a date folder to the s3 path (YYYYMMDD)
        "file_format": "csv_pipe_separated",
        "compression": "None",
        "single_file": False,
    },
}

# TODO: Check possibility of sending file compressed. if so, create a new SF Stage.
# TODO: Group Delta models and non-delta models into 2 different tasks rather than executing on dbt run for each model.
#       or separate into different dags??


def add_date_folder_to_s3_path(s3_path, start_date):
    """
    Function to add a date folder to the S3 path based on the provided start date.

    Args:
        s3_path (str): The original S3 path.
        start_date (str): The start date in 'YYYY-MM-DD' format. (use the `data_interval_start` macro)

    Returns:
        str: The updated S3 path with the date folder added.
    """
    if not s3_path.endswith("/"):
        s3_path += "/"
    return f"{s3_path}{start_date.replace('-', '')}"


def clean_s3_location(s3_path, table_name, dag=None, **context):
    """
    Function to clean up an S3 location by deleting all objects under a given prefix.

    Args:
        s3_path (str): The S3 path where the files are located.
        table_name (str): The name of the table whose files need to be cleaned.
        dag (DAG): The DAG object to which this task belongs. Default is None.
    """
    from urllib.parse import urlparse

    # Run the below queries to take the URL for the Stage in Snowflake.
    # This will allow us to find the bucket and set the prefix
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
    query_list = [
        f"desc stage {raw_db}.api.S3_STAGE_LOOKER_EXPORTS",
        """SELECT "property", parse_json("property_value")[0]::varchar url
                     FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))
                     where "property" = 'URL'
                  """,
    ]
    start_date = context["dag_run"].data_interval_start.date().strftime("%Y-%m-%d")

    if TABLES_TO_EXPORT[table_name].get("add_date_folder", False):
        s3_path = add_date_folder_to_s3_path(s3_path, start_date)

    res = execute_query(query_list, returns_results=True)
    parsed_stage_url = urlparse(res[1][0]["URL"])
    bucket_name = parsed_stage_url.netloc
    path = parsed_stage_url.path.lstrip("/")
    prefix = path + s3_path + "/" + table_name

    log.info(f"Cleaning S3 location: {prefix}")

    files_to_delete = S3ListOperator(
        task_id=f"list_s3_files_{table_name}",
        bucket=bucket_name,
        prefix=f"{prefix}*",
        dag=dag,
        aws_conn_id="s3_conn",
        apply_wildcard=True,
    ).execute(context=context)

    print(files_to_delete)
    print(f"Deleting objects under prefix: {prefix}")
    S3DeleteObjectsOperator(
        task_id=f"delete_s3_objects_{table_name}",
        bucket=bucket_name,
        keys=files_to_delete,
        dag=dag,
        aws_conn_id="s3_conn",
    ).execute(context=context)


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
    outbound_integrations_db = os.getenv(
        "SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB", "DEV_OUTBOUND_INTEGRATIONS"
    )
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
            csv_file_name = f"{table_name}" + (
                ".json" if file_format == "json_format" else ".csv"
            )
        else:
            csv_file_name = f"{table_name}"

    if add_date_folder:
        s3_path = add_date_folder_to_s3_path(s3_path, start_date)

    field_optionally_enclosed_by = (
        'FIELD_OPTIONALLY_ENCLOSED_BY = \'"\'' if 'csv' in file_format.lower() else ''
    )

    unload_sql = f"""
        USE SCHEMA {raw_db}.API;
        COPY INTO @S3_STAGE_LOOKER_EXPORTS/{s3_path}/{csv_file_name}
        from {outbound_integrations_db}.{schema}.{table_name}
        FILE_FORMAT = (
            FORMAT_NAME = '{file_format}'
            {f'COMPRESSION = {compression}' if compression else ''}
            {field_optionally_enclosed_by}
        )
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
