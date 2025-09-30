from datetime import datetime, timedelta
import pandas as pd
import os
import logging
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.snowflake_utils import Snowflake
from deel_custom_packages.hooks.github import GithubHook
from snowflake.connector.pandas_tools import write_pandas

# Environment and table config (shared with DAG)
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = "LOADING" if is_prod() else "DEV"
schema = "API"
table_name = "GITHUB_COPILOT_METRICS"
default_start_date = "2025-06-30"

log = logging.getLogger("airflow.task")


# Columns and data types for GitHub Copilot metrics data
copilot_metrics_columns = [
    ("date", "TIMESTAMP_NTZ"),
    ("total_active_users", "NUMBER"),
    ("total_engaged_users", "NUMBER"),
    # IDE Code Completions metrics - extracted fields
    ("ide_code_completions_engaged_users", "NUMBER"),
    ("ide_code_completions_languages", "VARIANT"),  # JSON array
    ("ide_code_completions_editors", "VARIANT"),    # JSON array
    # IDE Chat metrics - extracted fields
    ("ide_chat_engaged_users", "NUMBER"),
    ("ide_chat_editors", "VARIANT"),  # JSON array
    # GitHub.com Chat metrics - extracted fields
    ("dotcom_chat_engaged_users", "NUMBER"),
    ("dotcom_chat_models", "VARIANT"),  # JSON array
    # GitHub.com Pull Request metrics - extracted fields
    ("dotcom_pr_engaged_users", "NUMBER"),
    ("dotcom_pr_repositories", "VARIANT"),
]


def get_previous_day_date() -> str:
    """
    Returns the previous day's date in YYYY-MM-DD format.
    GitHub Copilot metrics are processed once per day for the previous day.
    """
    today = datetime.now().date()
    prev_day = today - timedelta(days=1)
    return prev_day.strftime("%Y-%m-%d")


def get_extraction_date() -> str | None:
    """
    Determines the date for extracting data from the GitHub Copilot API.
    Logic:
      - Reads the latest 'date' from the Snowflake table.
      - If the table is missing or empty, uses a default start date of 2025-01-01.
      - If the latest date is older than yesterday, fetches from the day after the latest date up to yesterday.
      - If the latest date is yesterday, returns None to indicate no extraction needed.
    Returns:
        str | None: Date in YYYY-MM-DD format, or None if no extraction needed.
    """
    # Get yesterday's date
    yesterday = get_previous_day_date()

    # Use get_last_updated_at to get latest date
    log.info(f"Connecting to Snowflake to get latest date from {raw_db}.{schema}.{table_name}")
    conn = Snowflake(snowflake_env="prod" if is_prod() else "dev")

    try:
        latest_date = conn.get_last_updated_at(
            database=raw_db,
            schema_name=schema,
            table_name=table_name,
            date_col="date",
            default=default_start_date
        )
        log.info(f"Latest date from Snowflake: {latest_date} (type: {type(latest_date)})")
    except Exception as e:
        log.error(f"Error getting latest date from Snowflake: {str(e)}")
        log.info(f"Using default start date due to error: {default_start_date}")
        latest_date = default_start_date

    # Determine extraction date based on latest_date
    if latest_date:
        if isinstance(latest_date, str):
            latest_date_str = latest_date
        elif hasattr(latest_date, 'strftime'):
            latest_date_str = latest_date.strftime("%Y-%m-%d")
        else:
            latest_date_str = str(latest_date)

        # Calculate comparison dates
        today = datetime.now().date()
        yesterday_dt = today - timedelta(days=1)
        two_days_ago_dt = today - timedelta(days=2)

        log.info(f"Date comparison: today={today}, yesterday={yesterday_dt}, latest_date={latest_date_str}")

        if latest_date_str == yesterday:
            # Data is already up to date - no extraction needed
            log.info("Latest date is yesterday - data is already up to date. No extraction needed.")
            return None
        elif latest_date_str < two_days_ago_dt.strftime("%Y-%m-%d"):
            # Need to catch up - start from day after latest date
            latest_date_dt = datetime.strptime(latest_date_str, "%Y-%m-%d").date()
            start_date = latest_date_dt + timedelta(days=1)
            log.info(f"Latest date is old, catching up from: {start_date}")
            return start_date.strftime("%Y-%m-%d")
        else:
            # Latest date is recent but not yesterday, get from day after latest date to yesterday
            latest_date_dt = datetime.strptime(latest_date_str, "%Y-%m-%d").date()
            start_date = latest_date_dt + timedelta(days=1)
            log.info(f"Latest date is recent, fetching from: {start_date} to {yesterday}")
            return start_date.strftime("%Y-%m-%d")
    else:
        # No latest date found, use default
        log.info(f"No latest date found, using default: {default_start_date}")
        return default_start_date


def extract_data(**context) -> list[dict]:
    """
    Extracts GitHub Copilot metrics data from the GitHub API for the calculated date range.
    Returns:
        list[dict]: List of records fetched from the API, or empty list if no extraction needed.
    """
    log.info("Checking if data extraction is needed")
    extraction_date = get_extraction_date()

    if extraction_date is None:
        log.info("No data extraction needed - data is already up to date")
        return []

    log.info(f"Fetching GitHub Copilot metrics from date: {extraction_date}")

    # Calculate date range for the API call - from extraction_date to yesterday
    since_date = f"{extraction_date}T00:00:00Z"
    yesterday = get_previous_day_date()
    until_date = f"{yesterday}T23:59:59Z"

    log.info(f"API call parameters: since={since_date}, until={until_date}")

    hook = GithubHook(secret_key="GITHUB_COPILOT_INGESTION_TOKEN", **context)

    # Call the GitHub Copilot metrics API
    endpoint = "orgs/letsdeel/copilot/metrics"
    params = {
        "since": since_date,
        "until": until_date,
        "per_page": 100
    }

    try:
        response = hook.get(endpoint=endpoint, params=params)

        # Handle different response formats
        if isinstance(response, dict) and "data" in response:
            records = response["data"]
        elif isinstance(response, list):
            records = response
        else:
            records = [response] if response else []

        log.info(f"Fetched {len(records)} records from GitHub Copilot API")
        return records
    except Exception as e:
        log.error(f"Error fetching data from GitHub API: {str(e)}")
        log.error(f"Endpoint: {endpoint}")
        log.error(f"Params: {params}")
        raise


def transform_data(records: list) -> pd.DataFrame:
    """
    Transforms raw GitHub Copilot metrics records for loading into Snowflake.
    Extracts key fields from JSON without any calculations.
    Returns a pandas DataFrame.
    """
    log.info("Transforming GitHub Copilot metrics data")

    if not records:
        log.info("No data to transform - returning empty DataFrame")
        return pd.DataFrame()

    transformed_records = []

    for record in records:
        # Extract base fields
        transformed_record = {
            "date": record.get("date"),
            "total_active_users": record.get("total_active_users"),
            "total_engaged_users": record.get("total_engaged_users"),
        }

        # Extract IDE Code Completions data
        ide_code_completions = record.get("copilot_ide_code_completions", {})
        transformed_record.update({
            "ide_code_completions_engaged_users": ide_code_completions.get("total_engaged_users"),
            "ide_code_completions_languages": ide_code_completions.get("languages", []),
            "ide_code_completions_editors": ide_code_completions.get("editors", [])
        })

        # Extract IDE Chat data
        ide_chat = record.get("copilot_ide_chat", {})
        transformed_record.update({
            "ide_chat_engaged_users": ide_chat.get("total_engaged_users"),
            "ide_chat_editors": ide_chat.get("editors", [])
        })

        # Extract GitHub.com Chat data
        dotcom_chat = record.get("copilot_dotcom_chat", {})
        transformed_record.update({
            "dotcom_chat_engaged_users": dotcom_chat.get("total_engaged_users"),
            "dotcom_chat_models": dotcom_chat.get("models", [])
        })

        # Extract GitHub.com Pull Request data
        dotcom_pr = record.get("copilot_dotcom_pull_requests", {})
        transformed_record.update({
            "dotcom_pr_engaged_users": dotcom_pr.get("total_engaged_users"),
            "dotcom_pr_repositories": dotcom_pr.get("repositories", [])
        })

        transformed_records.append(transformed_record)

    log.info(f"Transformed {len(transformed_records)} records from {len(records)} original records")

    df = pd.DataFrame(transformed_records)

    if df.empty:
        log.info("No data after transformation - returning empty DataFrame")
        return df

    # Convert date column
    df['date'] = pd.to_datetime(df['date'])

    log.info(f"Transformed data shape: {df.shape}")
    log.info(f"Columns: {df.columns.tolist()}")

    return df


def load_to_snowflake(data: pd.DataFrame) -> None:
    """
    Loads transformed GitHub Copilot metrics data into Snowflake.
    Creates table if it does not exist, otherwise appends rows.
    """
    log.info("Loading GitHub Copilot metrics data to Snowflake using write_pandas")

    if data is None or len(data) == 0:
        log.info("No data to load - DataFrame is empty or None (data already up to date)")
        return

    log.info(f"DataFrame info: shape={data.shape}, columns={data.columns.tolist()}")
    log.info(f"First few rows:\n{data.head()}")

    try:
        conn_wrapper = Snowflake(snowflake_env="prod" if is_prod() else "dev")
        conn = conn_wrapper._snowflake_connection()

        # Set warehouse, role, and schema before writing
        log.info(f"Setting warehouse to: {warehouse}")
        conn.cursor().execute(f"use warehouse {warehouse};")

        log.info(f"Setting schema to: {raw_db}.{schema}")
        conn.cursor().execute(f"use schema {raw_db}.{schema};")

        log.info(f"Setting role to: {role}")
        conn.cursor().execute(f"use role {role};")

        # Verify current settings
        res = conn.cursor().execute("select current_role();")
        res2 = conn.cursor().execute("select current_database();")
        res3 = conn.cursor().execute("select current_schema();")
        log.info(f"CURRENT ROLE: {res.fetchone()}")
        log.info(f"CURRENT DB: {res2.fetchone()}")
        log.info(f"CURRENT SCHEMA: {res3.fetchone()}")

        # Check if table exists before writing
        check_table = conn.cursor().execute(f"SHOW TABLES LIKE '{table_name}' IN SCHEMA {raw_db}.{schema};")
        table_exists = check_table.fetchone()
        log.info(f"Table {table_name} exists: {table_exists is not None}")

        log.info(f"Inserting {len(data)} rows into {raw_db}.{schema}.{table_name}")

        # Write data to Snowflake
        success, nchunks, nrows, _ = write_pandas(
            conn=conn,
            df=data,
            database=raw_db,
            schema=schema,
            table_name=table_name,
            quote_identifiers=False,
            auto_create_table=True,
            use_logical_type=True,
            table_type=""
        )

        log.info(f"Write operation result: success={success}, nchunks={nchunks}, nrows={nrows}")

        if success:
            log.info(f"Successfully loaded {nrows} rows into {raw_db}.{schema}.{table_name}")

            # Verify the data was actually inserted
            verify_query = f"SELECT COUNT(*) as row_count FROM {raw_db}.{schema}.{table_name};"
            verify_result = conn.cursor().execute(verify_query)
            row_count = verify_result.fetchone()[0]
            log.info(f"Verification: Table now contains {row_count} total rows")
        else:
            log.error("Failed to load data into Snowflake")

    except Exception as e:
        log.error(f"Error loading data to Snowflake: {str(e)}")
        raise
