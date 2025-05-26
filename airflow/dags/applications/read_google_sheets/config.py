from dag_owners.owners import get_owner
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.hooks.processing.ingestion.gsheet_ingestion_hook import GSheetIngestionHook
from enum import Enum
import json
import os


class Schedules(Enum):
    MINUTES_15 = "*/15 * * * *"
    MINUTES_30 = "*/30 * * * *"
    HOURS_01 = "0 * * * *"
    HOURS_02 = "0 */2 * * *"
    HOURS_03 = "0 */3 * * *"
    HOURS_06 = "0 */6 * * *"
    HOURS_12 = "0 */12 * * *"
    DAYS_01 = "0 0 * * *"


raw_db = os.getenv("RAW_DB", "DEV_RAW")
schema = "google_sheets"
ingestion_configs = [
    {
        "sheet_name": "test_sheet",
        "sheet_url": "https://docs.google.com/spreadsheets/d/1p08gPSwm5CMnbiqTzWGW-7ay5uojD8PHnWbc7b6fJ70/edit?gid=1531355575#gid=1531355575", # noqa
        "named_range": "Main",
        "database": raw_db,
        "schema": schema,
        "schedule": Schedules.HOURS_01.value,
    },
    {
        "sheet_name": "test_safeguard_policy_cyles",
        "sheet_url": "https://docs.google.com/spreadsheets/d/1PHgZrminZXhN-1V7Oq4g2vx1Ykeg_hHfZ3F3Jj40U48/edit?gid=0#gid=0",  # noqa
        "named_range": "FivetranIngestion",
        "database": raw_db,
        "schema": schema,
        "schedule": Schedules.HOURS_01.value,
    },
    {
        "sheet_name": "test_HORSEMAN_SUBREGION_SQO_TARGETS",
        "sheet_url": "https://docs.google.com/spreadsheets/d/1EZdxRz_X_RICbB1ZTvNx9maj9mfzQaLCiQeWNYHdGbw",
        "named_range": "MonthlySQOTargets",
        "database": raw_db,
        "schema": schema,
        "schedule": Schedules.HOURS_06.value,
    },
]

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
    sheet_name: str,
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
        sheet_name=sheet_name,
        sheet_url=sheet_url,
        named_range=named_range,
        database=database,
        schema=schema,
        service_account_info=get_service_account_info(),
        **kwargs,
    )

    hook.ingest_via_snowflake_stage()
