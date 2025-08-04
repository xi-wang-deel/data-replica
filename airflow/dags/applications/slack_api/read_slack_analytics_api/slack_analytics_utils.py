import os
import logging
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
from slack_bolt import App
from slack_sdk.errors import SlackApiError
from airflow.models.variable import Variable
from deel_custom_packages.utils.aws_utils import S3Interface, Secrets
from deel_custom_packages.utils.os_utils import create_directory
from deel_custom_packages.utils.snowflake_utils import create_table, execute_query
from deel_custom_packages.utils.airflow_utils import is_prod


"""
This file is used to read analytics from slack API. https://api.slack.com/methods/admin.analytics.getFile
It downloads files with aggregated data about public channels, members and channel metadata
"""

log = logging.getLogger(__name__)

DB = os.getenv("SNOWFLAKE_RAW_DB")
SCHEMA_NAME = "slack_api"
ROLE = "LOADER" if is_prod() else "DEVELOPER"
WAREHOUSE = "LOADING" if is_prod() else "DEV"
STORAGE_INTEGRATION = "S3_DEEL_DATA_INTEG" if is_prod() else "S3_DEEL_DATA_INTEG_DEV"
S3_BUCKET = Variable.get("s3_bucket", "deel-data-dev")
S3_FOLDER = os.path.join("archives", SCHEMA_NAME)
TABLE_CONFIGS = {
    "analytics_public_channels": {
        "type": "public_channel",
        "columns": {
            "enterprise_id": "varchar",
            "team_id": "varchar",
            "originating_team": "variant",
            "channel_id": "varchar",
            "date_created": "bigint",
            "date_last_active": "bigint",
            "total_members_count": "integer",
            "full_members_count": "integer",
            "guest_members_count": "integer",
            "messages_posted_count": "integer",
            "messages_posted_by_members_count": "integer",
            "members_who_viewed_count": "integer",
            "members_who_posted_count": "integer",
            "reactions_added_count": "integer",
            "visibility": "varchar",
            "channel_type": "varchar",
            "is_shared_externally": "boolean",
            "shared_with": "array",
            "externally_shared_with_organizations": "array",
            "date": "date",
            "_ingested_at": "timestamp_ntz default current_timestamp",
        },
    },
    "analytics_public_channels_metadata": {
        "type": "public_channel",
        "metadata_only": True,
        "drop_first": True,  # This table only contains metadata. So we can drop it at each run.
        "columns": {
            "channel_id": "varchar",
            "name": "varchar",
            "topic": "varchar",
            "description": "varchar",
            "date": "date",
            "_ingested_at": "timestamp_ntz default current_timestamp",
        },
    },
    "analytics_members": {
        "type": "member",
        "columns": {
            "channel_messages_posted_count": "int",
            "date": "date",
            "date_claimed": "bigint",
            "email_address": "varchar",
            "enterprise_id": "varchar",
            "files_added_count": "int",
            "is_active": "boolean",
            "is_active_android": "boolean",
            "is_active_apps": "boolean",
            "is_active_desktop": "boolean",
            "is_active_ios": "boolean",
            "is_active_slack_connect": "boolean",
            "is_active_workflows": "boolean",
            "is_billable_seat": "boolean",
            "is_guest": "boolean",
            "messages_posted_count": "int",
            "reactions_added_count": "int",
            "search_count": "int",
            "slack_calls_count": "int",
            "slack_huddles_count": "int",
            "team_id": "varchar",
            "total_calls_count": "int",
            "user_id": "varchar",
            "_ingested_at": "timestamp_ntz default current_timestamp",
        },
    },
}

STAGE_NAME = f"{DB}.{SCHEMA_NAME}.{SCHEMA_NAME}_stage"
CREATE_STAGE = f"""CREATE OR REPLACE STAGE {STAGE_NAME}
                    URL='s3://{os.path.join(S3_BUCKET, S3_FOLDER)}/'
                    STORAGE_INTEGRATION = {STORAGE_INTEGRATION}
                    FILE_FORMAT = (TYPE = 'JSON');"""

CHECK_DATE_GAPS = f"""
 create temp table {DB}.{SCHEMA_NAME}.date_spine
    as (
         SELECT DATEADD(DAY, SEQ4(), '2024-02-16') AS dates
         FROM TABLE(GENERATOR(ROWCOUNT=> {{date_difference}}))
      );
      select distinct dates::date as dates
      from {DB}.{SCHEMA_NAME}.date_spine as sp
        left join {DB}.{SCHEMA_NAME}.{{table_name}} as pub on pub.date = sp.dates
        where pub.date is null
        order by 1"""


def get_public_channel_analytics(
    app: App, date: str, type: str, table_name: str, metadata_only=False
):
    """
    type: 'public_channel' or 'member'
    """
    log.info(f"Fetching {table_name} for {date}")
    file_name = f"{table_name}_{date.replace('-','')}.json.gz"
    local_path = os.path.join("/tmp", SCHEMA_NAME, table_name)
    filepath = os.path.join(local_path, file_name)
    if metadata_only:
        log.info("Fetching metadata only")
        res = app.client.admin_analytics_getFile(type=type, metadata_only=metadata_only)
    else:
        res = app.client.admin_analytics_getFile(date=date, type=type)
    create_directory(directory_path=local_path)
    with open(filepath, "wb") as f:
        f.write(res.data)
    log.info(f"File written to {filepath}")
    return filepath


def write_to_s3(filepath: str, table_name: str):
    s3_file_name = os.path.join(
        "archives", SCHEMA_NAME, table_name, os.path.basename(filepath)
    )
    s3 = S3Interface(bucket_name=S3_BUCKET)
    s3.write(file_path=filepath, s3_file_name=s3_file_name)
    return s3_file_name


def extract_and_stage(
    date: str,
    table_name: str,
):
    """
    Extracts slack analytics of type `type` for date `date` using the App client `app`.
    The data is written to S3 and the S3 path is logged.
    """
    type = TABLE_CONFIGS[table_name]["type"]
    metadata_only = TABLE_CONFIGS[table_name].get("metadata_only", False)
    app = App(token=Secrets.get_secret(secret_id="SLACK_BOT_USER_TOKEN", secret_name="deel-data-platform-api"))

    try:
        filepath = get_public_channel_analytics(
            app=app,
            date=date,
            type=type,
            table_name=table_name,
            metadata_only=metadata_only,
        )
    except SlackApiError as e:
        log.warning(
            f"""WARNING: Fetching data for {table_name} failed, with error: {e.response['error']}.
                This will not raise an exception."""
        )
        return ""

    staged_file = write_to_s3(filepath=filepath, table_name=table_name)
    return os.path.basename(staged_file)


def create_snowflake_table(table_name: str, column_dict: dict):
    create_table(
        db=DB, schema=SCHEMA_NAME, table_name=table_name, column_dict=column_dict
    )


def general_snowflake_setup():
    """
    Creates the Snowflake schema and stage for the slack analytics data.

    The stage is created in the same location as the schema.
    """
    execute_query(
        query="CREATE SCHEMA IF NOT EXISTS {DB}.{SCHEMA_NAME}",
        role=ROLE,
        warehouse=WAREHOUSE,
    )
    execute_query(query=CREATE_STAGE, role=ROLE, warehouse=WAREHOUSE)


def days_in_range(start_date, end_date):
    """
    Given a start date and an end date, returns a list of days between them.
    """
    start = datetime.strptime(start_date, "%Y-%m-%d").date()
    end = datetime.strptime(end_date, "%Y-%m-%d").date()
    days = []

    current = start
    while current <= end:
        days.append(current.isoformat())
        current += timedelta(days=1)
    return days


def backfill(
    table_name, start_date=None, end_date=None, date_list: list | set = None
) -> list:
    """
    Backfills slack analytics for a given table from start_date to end_date.
    Each day is processed in parallel up to max_concurrency, and the results
    are stored in an S3 bucket. The function waits 1 minute between each
    batch of max_concurrency days to avoid hitting the rate limits of the
    Slack API (20 calls/min).

    Args:
        table_name (str): The name of the table to backfill.
        start_date (str): The start date of the backfill, in the format "YYYY-MM-DD".
        end_date (str): The end date of the backfill, in the format "YYYY-MM-DD".
        date_list (list|set): A list or a set of dates to backfill.

    Returns:
        list[str]: A list of the files staged in S3.
    """
    if date_list:
        dates = date_list
    else:
        dates = days_in_range(start_date, end_date)
    files = []
    max_concurrency = 20
    start = 0
    while start <= len(dates):
        with ThreadPoolExecutor(max_workers=max_concurrency) as executor:
            res = executor.map(
                lambda x: extract_and_stage(date=x, table_name=table_name),
                dates[start : start + max_concurrency],
            )
        files.extend([file for file in res if file])
        start += max_concurrency
        # Sleep for 1 minute to avoid hitting rate limits (20 calls/min)
        time.sleep(60)
    return files


def check_configs(**context):
    params = context["params"]
    start_date = params["start_date"]
    end_date = params["end_date"]
    table_name = params["table_name"]
    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    if start_date != "YYYY-MM-DD" and end_date != "YYYY-MM-DD" and table_name:
        if table_name not in list(TABLE_CONFIGS.keys()):
            raise ValueError(
                "table_name must be one of: " + ", ".join(list(TABLE_CONFIGS.keys()))
            )
        if start_date > end_date or start_date >= today:
            raise ValueError("start_date must be before end_date and today!")
        try:
            datetime.strptime(start_date, "%Y-%m-%d")
            datetime.strptime(end_date, "%Y-%m-%d")
        except ValueError:
            raise ValueError("start_date and end_date must be in YYYY-MM-DD format")
        return ["backfill.setup_snowflake_table"]

    return [
        f"extract_and_load_{table_name}.setup_snowflake_table"
        for table_name in TABLE_CONFIGS.keys()
    ]


def check_date_gaps(table_name):
    date_difference = datetime.now(timezone.utc) - datetime(
        2024, 2, 16, tzinfo=timezone.utc
    )
    res = execute_query(
        CHECK_DATE_GAPS.format(
            table_name=table_name, date_difference=date_difference.days
        ).split(";"),
        returns_results=True,
        database=DB,
    )
    return [str(row["DATES"]) for row in res[1]]


if __name__ == "__main__":
    pass
