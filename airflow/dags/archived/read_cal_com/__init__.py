from datetime import datetime
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod, log
from deel_custom_packages.utils.os_utils import get_current_folder_name, delete_files
from deel_custom_packages.utils.snowflake_utils import SnowflakeLoader, insert_delta_data
from applications.read_cal_com.utils.cal_com_api import CalComAPI


CONFIG = {"bookings": "RAW.API.CAL_BOOKINGS"}
DB_PREFIX = "DEV_" if not is_prod() else ""
RAW_DB = "DEV_RAW" if not is_prod() else "RAW"
ROLE = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
WAREHOUSE = "LOADING" if is_prod() else "DEV"
SCHEMA = "API"
TABLE_NAME = "CAL_BOOKINGS"

default_args = {
    "owner": get_owner("data_platform"),
    "params": {
        "start_page": None,
        "end_page": None,
    },
}


@dag(
    dag_id=get_current_folder_name(),  # read_cal_com
    schedule="37 0 * * *" if is_prod() else None,
    start_date=datetime(2024, 6, 7),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    default_args=default_args,
    description="Loads bookings data from CalCom API to Snowflake",
    tags=["ingestion", "api", "cal"],
    catchup=False,
)
def main():

    @task
    def extract_bookings_data(**kwargs):
        """Extracts booking data and stages in snowflake"""
        cal_api = CalComAPI(
            tasks=5,
            endpoint="bookings",
            start_page=kwargs["params"]["start_page"],
            end_page=kwargs["params"]["end_page"],
        )
        log.info(
            f"Extracting data from endpoint {cal_api.endpoint} using {cal_api.tasks} threads."
        )
        filepath = cal_api.extract_booking_data()
        #  TODO: Stage data on S3 First once we can make the process incremental.
        #  For, now stage data straight into Snowflake
        full_table_name = DB_PREFIX + CONFIG["bookings"]
        loader = SnowflakeLoader(
            filepath,
            full_table_name, "JSON",
            add_audit_cols=True,
            stage="@raw.api.airflow/cal_bookings"
        )
        stage_filepath = loader.load_stage()
        delete_files(file_patterns=["cal_bookings*"])
        return stage_filepath

    @task
    def load_data(stage_filepath):
        log.info(f"Loading file into table {stage_filepath}")
        full_table_name = DB_PREFIX + CONFIG["bookings"]
        loader = SnowflakeLoader(
            stage_filepath, full_table_name, "JSON", add_audit_cols=True, is_delta_load=True
        )
        # loader.load()
        loader.create_table(stage_file_path=stage_filepath)
        loader.load_table(stage_file_path=stage_filepath)

    @task
    def merge_data():
        insert_delta_data(db=RAW_DB, table_name=TABLE_NAME, unique_key="id", role=ROLE, warehouse=WAREHOUSE)

    filepath = extract_bookings_data()
    load_data(filepath) >> merge_data()


main()
