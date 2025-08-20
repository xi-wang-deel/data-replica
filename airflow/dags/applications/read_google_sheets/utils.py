from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod, log
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.hooks.processing.ingestion.gsheet_ingestion_hook import GSheetIngestionHook
from deel_custom_packages.utils.snowflake_utils import Snowflake
from enum import Enum
import json
import os
import yaml


class Schedules(Enum):
    MINUTES_15 = "*/15 * * * *"
    MINUTES_30 = "*/30 * * * *"
    HOURS_01 = "8 * * * *"
    HOURS_02 = "22 */2 * * *"
    HOURS_03 = "13 */3 * * *"
    HOURS_06 = "37 */6 * * *"
    HOURS_12 = "49 */12 * * *"
    DAYS_01 = "12 2 * * *"


raw_db = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
people_analytics_raw_db = "PEOPLE_ANALYTICS_RAW" if is_prod() else "DEV_RAW"
raw_db_role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
people_analytics_role = "PEOPLE_ANALYTICS_LOADER" if is_prod() else "PLATFORM_DEVELOPER"
people_analytics_group_name = "people"
schema = "google_sheets_inhouse_ingestion"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
with open(abs_config_path, "r") as file:
    ingestion_configs_raw = yaml.safe_load(file)

ingestion_configs = []
for raw_config in ingestion_configs_raw:
    config = raw_config.copy()
    config["schedule"] = Schedules[raw_config["schedule"]].value
    config["database"] = people_analytics_raw_db if config["owner"].lower() == people_analytics_group_name else raw_db
    config["schema"] = schema
    config["table_name"] = config["table_name"].lower()
    config["enabled"] = config["enabled"] if "enabled" in config else True
    ingestion_configs.append(config)

dag_default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "retries": 0,
}


def get_service_account_info():
    """
    Fetches the Google Sheets service account secret from AWS Secrets Manager.
    """
    service_account_info = json.loads(
        Secrets.get_secret(secret_id="GOOGLE_SHEET_SERVICE_ACCOUNT", secret_name="deel-data-platform-api")
    )

    return service_account_info


def ingest_google_sheet(
    table_name: str,
    sheet_url: str,
    named_range: str,
    database: str,
    schema: str,
    owner: str,
    **kwargs,
):
    """
    Ingests data from a Google Sheet into Snowflake.
    """
    role = people_analytics_role if owner.lower() == people_analytics_group_name else raw_db_role

    hook = GSheetIngestionHook(
        sheet_name=table_name,
        sheet_url=sheet_url,
        named_range=named_range,
        database=database,
        schema=schema,
        service_account_info=get_service_account_info(),
        role=role,
        **kwargs,
    )

    hook.ingest_via_snowflake_stage()


def cleanup_tables(configs: list):
    """
    Checks if there is config for all the tables in the google_sheets_inhouse_ingestion schema.
    If there is no config, it will drop the table.
    """
    table_query = f"""
        select
            table_catalog,
            table_name
        from {raw_db}.information_schema.tables
        where table_schema = upper('{schema}')
        union all
        select
            table_catalog,
            table_name
        from {people_analytics_raw_db}.information_schema.tables
        where table_schema = upper('{schema}')
    """
    conn = Snowflake(snowflake_env="prod")
    tables = conn.execute_query(table_query, returns_results=True)
    for table in tables:
        has_config = any(config["table_name"].lower() == table["TABLE_NAME"].lower() for config in configs)
        if has_config:
            log.info(f"Table {table['TABLE_NAME']} has config, skipping cleanup")
        else:
            log.info(f"Table {table['TABLE_NAME']} does not have config, dropping table")
            role = people_analytics_role if table["TABLE_CATALOG"] == people_analytics_raw_db else raw_db_role
            conn.drop_table(db=table["TABLE_CATALOG"], schema=schema, table_name=table["TABLE_NAME"], role=role)
