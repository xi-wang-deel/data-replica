from deel_custom_packages.utils.airflow_utils import is_prod

from deel_custom_packages.hooks.processing.ingestion.s3_data_import_hook import (
    FileFormats,
    S3DataImportHook
)


def get_source_configs():
    """
    This function returns a list of Data Import source configurations
    that will be used to trigger the data import routines.
    """

    return {
        "safeguard_pay": [
            {
                "snowflake_schema": "SAFEGUARD_PAY_IMPORT",
                "snowflake_table": "cerebro_master_odbc_format",
                "snowflake_stage": "safeguard_pay_stage",
                "snowflake_stage_file_path": "cerebro_master_-_odbc_format/",
                "file_format": FileFormats.PARQUET,
                "overwrite": True
            },
            {
                "snowflake_schema": "SAFEGUARD_PAY_IMPORT",
                "snowflake_table": "crf_and_po_live_currency_conversion",
                "snowflake_stage": "safeguard_pay_stage",
                "snowflake_stage_file_path": "crf_&_po_live_currency_conversion/",
                "file_format": FileFormats.PARQUET,
                "overwrite": True
            },
            {
                "snowflake_schema": "SAFEGUARD_PAY_IMPORT",
                "snowflake_table": "crf_and_cerebro_join",
                "snowflake_stage": "safeguard_pay_stage",
                "snowflake_stage_file_path": "crf_and_cerebro_join/",
                "file_format": FileFormats.PARQUET,
                "overwrite": True
            },
            {
                "snowflake_schema": "SAFEGUARD_PAY_IMPORT",
                "snowflake_table": "gmp_zendesk_tickets_with_assignee",
                "snowflake_stage": "safeguard_pay_stage",
                "snowflake_stage_file_path": "gmp_zendesk_tickets_with_assignee/",
                "file_format": FileFormats.PARQUET,
                "overwrite": True
            },
            {
                "snowflake_schema": "SAFEGUARD_PAY_IMPORT",
                "snowflake_table": "new_allocation_etl",
                "snowflake_stage": "safeguard_pay_stage",
                "snowflake_stage_file_path": "new_allocation_etl/",
                "file_format": FileFormats.PARQUET,
                "overwrite": True
            },
            {
                "snowflake_schema": "SAFEGUARD_PAY_IMPORT",
                "snowflake_table": "zendesk_payroll_survey_results",
                "snowflake_stage": "safeguard_pay_stage",
                "snowflake_stage_file_path": "zendesk_payroll_survey_results/",
                "file_format": FileFormats.PARQUET,
                "overwrite": True
            }
        ]
    }


def get_s3_data_import_client(snowflake_schema: str) -> S3DataImportHook:
    """
    This function returns an instance of S3DataImportHook
    setting the desired acocunt, warehouse and role information.

    Args:
        snowflake_schema (str): Target Snowflake schema.

    Returns:
        S3DataImportHook: An instance of S3DataImportHook.
    """

    return S3DataImportHook(
        snowflake_environment="prod" if is_prod() else "dev",
        snowflake_role="LOADER" if is_prod() else "DEVELOPER",
        snowflake_warehouse="LOADING" if is_prod() else "DEV",
        snowflake_target_database="RAW" if is_prod() else "DEV_RAW",
        snowflake_target_schema=snowflake_schema
    )
