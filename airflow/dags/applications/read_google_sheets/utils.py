from dag_owners.owners import get_owner
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.hooks.processing.ingestion.gsheet_ingestion_hook import GSheetIngestionHook
from enum import Enum
import json
import os
import yaml


class Schedules(Enum):
    MINUTES_15 = "*/15 * * * *"
    MINUTES_30 = "*/30 * * * *"
    HOURS_01 = "0 * * * *"
    HOURS_02 = "0 */2 * * *"
    HOURS_03 = "0 */3 * * *"
    HOURS_06 = "0 */6 * * *"
    HOURS_12 = "0 */12 * * *"
    DAYS_01 = "0 0 * * *"


raw_db = os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW")
schema = "google_sheets_inhouse_ingestion"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
with open(abs_config_path, "r") as file:
    ingestion_configs_raw = yaml.safe_load(file)

ingestion_configs = []
for raw_config in ingestion_configs_raw:
    config = raw_config.copy()
    config["schedule"] = Schedules[raw_config["schedule"]].value
    config["database"] = raw_db
    config["schema"] = schema
    ingestion_configs.append(config)
    print(config)

dag_default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "retries": 0,
}


def get_service_account_info():
    """
    Fetches the Google Sheets service account secret from AWS Secrets Manager.
    """
    service_account_info = json.loads(Secrets.get_secret("GOOGLE_SHEET_SERVICE_ACCOUNT"))

    return service_account_info


def ingest_google_sheet(
    table_name: str,
    sheet_url: str,
    named_range: str,
    database: str,
    schema: str,
    **kwargs,
):
    """
    Ingests data from a Google Sheet into Snowflake.
    """

    hook = GSheetIngestionHook(
        sheet_name=table_name,
        sheet_url=sheet_url,
        named_range=named_range,
        database=database,
        schema=schema,
        service_account_info=get_service_account_info(),
        **kwargs,
    )

    hook.ingest_via_snowflake_stage()
