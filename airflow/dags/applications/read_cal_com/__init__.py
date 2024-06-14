from datetime import datetime
from airflow.decorators import dag, task
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod, log
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import SnowflakeLoader
from applications.read_cal_com.utils.cal_com_api import CalComAPI, API_KEY


CONFIG = {"bookings": "RAW.API.CAL_BOOKINGS"}


@dag(
    dag_id=get_current_folder_name(),
    schedule="37 0 * * *",
    start_date=datetime(2024, 6, 7),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
)
def main():

    @task
    def extract_bookings_data():
        from airflow.utils.log.secrets_masker import mask_secret
        mask_secret(API_KEY)
        cal_api = CalComAPI(tasks=10, endpoint="bookings")
        log.info(
            f"Extracting data from endpoint {cal_api.endpoint} using {cal_api.tasks} threads."
        )
        filepath = cal_api.extract()
        return filepath

    @task
    def load_data(filepath):

        DB_PREFIX = ""
        if not is_prod():
            DB_PREFIX = "DEV_"
        full_table_name = DB_PREFIX + CONFIG["bookings"]
        loader = SnowflakeLoader(filepath, full_table_name, "JSON", add_audit_cols=True)
        loader.load()

    filepath = extract_bookings_data()
    load_data(filepath)


main()
