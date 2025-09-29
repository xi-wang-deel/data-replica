from datetime import datetime, timedelta
import pandas as pd
import os
import logging
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.snowflake_utils import Snowflake
from deel_custom_packages.hooks.cursor import CursorApiHook
from snowflake.connector.pandas_tools import write_pandas

# Environment and table config (shared with DAG)
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = "LOADING" if is_prod() else "DEV"
schema = "API"
table_name = "CURSOR_API_DAILY_USAGE"

log = logging.getLogger("airflow.task")

# Columns and data types for Daily Usage data
daily_usage_columns = [
    ("date", "TIMESTAMP_NTZ"),
    ("user_id", "STRING"),
    ("email", "STRING"),
    ("is_active", "BOOLEAN"),
    ("total_lines_added", "NUMBER"),
    ("total_lines_deleted", "NUMBER"),
    ("accepted_lines_added", "NUMBER"),
    ("accepted_lines_deleted", "NUMBER"),
    ("total_applies", "NUMBER"),
    ("total_accepts", "NUMBER"),
    ("total_rejects", "NUMBER"),
    ("total_tabs_shown", "NUMBER"),
    ("total_tabs_accepted", "NUMBER"),
    ("composer_requests", "NUMBER"),
    ("chat_requests", "NUMBER"),
    ("agent_requests", "NUMBER"),
    ("cmdk_usages", "NUMBER"),
    ("subscription_included_reqs", "NUMBER"),
    ("api_key_reqs", "NUMBER"),
    ("usage_based_reqs", "NUMBER"),
    ("bugbot_usages", "NUMBER"),
    ("most_used_model", "STRING"),
    ("apply_most_used_extension", "STRING"),
    ("tab_most_used_extension", "STRING"),
    ("client_version", "STRING"),
]


def get_previous_day_timestamps() -> tuple:
    """
    Returns start and end timestamps (in ms) for the previous day.
    """
    today = datetime.now().date()
    prev_day = today - timedelta(days=1)
    start_dt = datetime(prev_day.year, prev_day.month, prev_day.day, 0, 0, 0)
    end_dt = datetime(prev_day.year, prev_day.month, prev_day.day, 23, 59, 59)
    start_ts = int(start_dt.timestamp() * 1000)
    end_ts = int(end_dt.timestamp() * 1000)
    log.info(f"Previous day timestamps: start={start_ts}, end={end_ts}")
    return start_ts, end_ts


def get_extraction_timestamps() -> tuple[int, int] | None:
    """
    Determines the start and end timestamps (in milliseconds) for extracting data from the Cursor API.
    Logic:
      - Reads the latest 'date' from the Snowflake table.
      - If the table is missing or empty, uses a default start date of 2025-07-01.
      - If the latest date is older than (yesterday - 1), fetches from the day after the latest date up to yesterday.
      - If the latest date is (yesterday - 1), fetches only for the previous day.
      - If the latest date is yesterday, returns None to indicate no extraction needed.
    Returns:
        tuple[int, int] | None: (start_ts, end_ts) timestamps in milliseconds, or None if no extraction needed.
    """
    # Get end_ts as end of previous day
    _, end_ts = get_previous_day_timestamps()
    default_start = datetime(2025, 6, 30)
    # Use get_last_updated_at to get latest date
    log.info(f"Connecting to Snowflake to get latest date from {raw_db}.{schema}.{table_name}")
    conn = Snowflake(snowflake_env="prod" if is_prod() else "dev")

    try:
        latest_date = conn.get_last_updated_at(
            database=raw_db,
            schema_name=schema,
            table_name=table_name,
            date_col="date",
            default=default_start
        )
        log.info(f"Latest date from Snowflake: {latest_date} (type: {type(latest_date)})")
    except Exception as e:
        log.error(f"Error getting latest date from Snowflake: {str(e)}")
        log.info(f"Using default start date due to error: {default_start}")
        latest_date = default_start

    # Determine start_ts based on latest_date
    if latest_date:
        if isinstance(latest_date, str):
            latest_date_dt = pd.to_datetime(latest_date).date()
        elif hasattr(latest_date, 'date'):
            latest_date_dt = latest_date.date()
        else:
            latest_date_dt = latest_date

        # Calculate comparison dates
        today = datetime.now().date()
        yesterday = today - timedelta(days=1)
        two_days_ago = today - timedelta(days=2)

        log.info(f"Date comparison: today={today}, yesterday={yesterday}, latest_date={latest_date_dt}")

        if latest_date_dt == yesterday:
            # Data is already up to date - no extraction needed
            log.info("Latest date is yesterday - data is already up to date. No extraction needed.")
            return None
        elif latest_date_dt < two_days_ago:
            # Need to catch up - start from day after latest date
            start_dt = latest_date_dt + timedelta(days=1)
            start_ts = int(datetime(start_dt.year, start_dt.month, start_dt.day, 0, 0, 0).timestamp() * 1000)
            log.info(f"Latest date is old, catching up from: {start_dt} (timestamp: {start_ts})")
        else:
            # Latest date is recent but not yesterday, get previous day
            start_ts, _ = get_previous_day_timestamps()
            log.info(f"Latest date is recent, using previous day: {start_ts}")
    else:
        # No latest date found, use default
        start_ts = int(default_start.timestamp() * 1000)
        log.info(f"No latest date found, using default: {default_start} (timestamp: {start_ts})")

    # Convert timestamps to readable dates for logging
    start_date_readable = datetime.fromtimestamp(start_ts / 1000).strftime('%Y-%m-%d %H:%M:%S')
    end_date_readable = datetime.fromtimestamp(end_ts / 1000).strftime('%Y-%m-%d %H:%M:%S')

    log.info("Final extraction timestamps:")
    log.info(f"  Start: {start_ts} ({start_date_readable})")
    log.info(f"  End: {end_ts} ({end_date_readable})")
    log.info(f"  Time range: {(end_ts - start_ts) / (1000 * 60 * 60 * 24):.1f} days")

    return start_ts, end_ts


def extract_data(**context) -> list[dict]:
    """
    Extracts daily usage records from the Cursor API for the calculated time window.
    Uses start and end timestamps from get_extraction_timestamps().
    Returns:
        list[dict]: List of records fetched from the API, or empty list if no extraction needed.
    """
    log.info("Checking if data extraction is needed")
    timestamps = get_extraction_timestamps()

    if timestamps is None:
        log.info("No data extraction needed - data is already up to date")
        return []

    start_ts, end_ts = timestamps
    log.info("Fetching data from Cursor API")
    log.info(f"Extracting data for start_ts={start_ts}, end_ts={end_ts}")
    payload = {'startDate': start_ts, 'endDate': end_ts}
    hook = CursorApiHook(**context)
    daily_usage_data = hook.post(endpoint="teams/daily-usage-data", json=payload)
    records = daily_usage_data.get("data", daily_usage_data)
    log.info(f"Fetched {len(records)} records from Cursor API")
    return records


def transform_data(records: list) -> pd.DataFrame:
    """
    Transforms raw records for loading into Snowflake.
    - Renames columns to snake_case
    - Converts date field
    - Filters active users
    Returns a pandas DataFrame.
    """
    log.info("Transforming data: converting to DataFrame")
    df = pd.DataFrame(records)
    log.info(f"Initial DataFrame shape: {df.shape}")

    # Check if we have any data and if isActive column exists
    if df.empty:
        log.info("No data to transform - returning empty DataFrame")
        return df

    if 'isActive' not in df.columns:
        log.warning("isActive column not found in data. Available columns: " + str(df.columns.tolist()))
        return df

    # Filter active users before column transformation
    active_users = df[df.isActive]
    log.info(f"Filtered active users: {len(active_users)} out of {len(df)} total users")

    if active_users.empty:
        log.warning("No active users found in the data")
        return active_users

    df = active_users.copy()
    df['date'] = pd.to_datetime(df['date'], unit='ms')
    df = df.drop(columns='day')
    df.columns = df.columns.str.replace('([a-z])([A-Z])', r'\1_\2', regex=True).str.upper()
    df = df.reset_index(drop=True)
    log.info(f"Transformed columns: {df.columns.tolist()}")
    log.info(f"Final DataFrame shape: {df.shape}")
    return df


def load_to_snowflake(data: pd.DataFrame) -> None:
    """
    Loads transformed data into Snowflake.
    Creates table if it does not exist, otherwise appends rows.
    """
    log.info("Loading data to Snowflake using write_pandas")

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
