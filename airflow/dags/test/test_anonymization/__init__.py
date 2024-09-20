from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from datetime import datetime
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.os_utils import get_current_folder_name
import logging
import os


log = logging.getLogger("airflow.task")


RAW_DB = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
MAIN_TABLES = [
   f"{RAW_DB}.deel_public.profile",
   f"{RAW_DB}.deel_cards.addresses",
   f"{RAW_DB}.deel_public.users",
]
ANON_TABLES = [f"{table}_anon" for table in MAIN_TABLES]
TABLES_TO_SNAPSHOT = MAIN_TABLES + ANON_TABLES


default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),  # test_anonymization
    schedule="45 0 * * *",
    start_date=datetime(2024, 8, 26),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
)
def main():

    @task
    def snapshot_table(table_name: str):
        sql = f"""
        CREATE OR REPLACE TABLE {table_name}_temp AS
        SELECT * FROM {table_name};
        """

        execute_query(query=sql, log=f"{table_name}_temp created")

    snapshot_table.expand(table_name=TABLES_TO_SNAPSHOT)


main()
