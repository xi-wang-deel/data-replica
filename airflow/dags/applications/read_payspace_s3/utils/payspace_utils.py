import os
import logging
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    execute_query,
)
from deel_custom_packages.utils.airflow_utils import is_prod

log = logging.getLogger(__name__)

TABLES_CONFIG = [
    {
        "table_name": "customer_stats",
        "columns": {
            "Agency": "VARCHAR",
            "CompanyGroupID": "VARCHAR",
            "CompanyID": "VARCHAR",
            "CompanyName": "VARCHAR",
            "TransYearMonth": "VARCHAR",
            "Inactive": "VARCHAR",
            "BillingCurrency": "VARCHAR",
            "OutsourceCustomer": "VARCHAR",
            "Country": "VARCHAR",
            "RevenueType": "VARCHAR",
            "CountryCount": "VARCHAR",
            "CompanyCount": "VARCHAR",
            "EmpCount": "VARCHAR",
            "Amount": "VARCHAR",
            "_ingested_at": "TIMESTAMP DEFAULT CURRENT_TIMESTAMP",
        },
    },
    {
        "table_name": "revenue_detail_transactions",
        "columns": {
            "FinancialDocID": "VARCHAR",
            "DocumentType": "VARCHAR",
            "CompanyID": "VARCHAR",
            "CompanyName": "VARCHAR",
            "TransDate": "VARCHAR",
            "BillingCurrency": "VARCHAR",
            "PurchaseOrderNumber": "VARCHAR",
            "LineItemDescription": "VARCHAR",
            "LineItemDescriptionManual": "VARCHAR",
            "Outsource": "VARCHAR",
            "Qty": "VARCHAR",
            "Amount": "VARCHAR",
            "Total": "VARCHAR",
            "TotalInclVAT": "VARCHAR",
            "_ingested_at": "TIMESTAMP DEFAULT CURRENT_TIMESTAMP",
        },
    },
    {
        "table_name": "revenue_line_stats",
        "columns": {
            "CompanyGroupID": "VARCHAR",
            "CompanyID": "VARCHAR",
            "CompanyName": "VARCHAR",
            "TransYearMonth": "VARCHAR",
            "LineItemDescription": "VARCHAR",
            "RevenueType": "VARCHAR",
            "Amount": "VARCHAR",
            "_ingested_at": "TIMESTAMP DEFAULT CURRENT_TIMESTAMP",
        },
    },
]

STORAGE_INTEGRATION = "S3_DEEL_DATA_INTEG"
S3_BUCKET = "deel-data-import"
STAGE_URL = f"s3://{S3_BUCKET}/payspace/"
DB = os.getenv("SNOWFLAKE_RAW_DB")
SCHEMA = "payspace_s3"
STAGE_NAME = f"{DB}.api.s3_import_payspace"
FILE_FORMAT = f"{DB}.api.CSV_SKIP_HEADER"
ROLE = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
WAREHOUSE = "LOADING" if is_prod() else "DEV"

CREATE_STAGE = f"""
            CREATE STAGE IF NOT EXISTS {STAGE_NAME}
            URL='{STAGE_URL}'
            STORAGE_INTEGRATION = {STORAGE_INTEGRATION}
            file_format = {FILE_FORMAT};
            """
CREATE_SCHEMA = f"CREATE SCHEMA IF NOT EXISTS {DB}.{SCHEMA}"


def setup_snowflake_objects(table_name, column_dict):
    """creates the required objects in Snowflake"""

    execute_query([CREATE_SCHEMA, CREATE_STAGE], role=ROLE, warehouse=WAREHOUSE)
    create_table(
        db=DB,
        schema=SCHEMA,
        table_name=table_name,
        cols_dict=column_dict,
        drop_first=False,
    )
