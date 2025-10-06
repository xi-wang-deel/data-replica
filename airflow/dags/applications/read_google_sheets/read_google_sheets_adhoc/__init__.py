"""
This DAG refreshes a google sheet ingestion.
If the ingestion already exists, only the table name should ne passed in the params. The DAG will refresh the table in
google_sheets_inhouse_ingestion schema.
If the ingestion does not exist, the DAG will create a new table in the google_sheets_inhouse_ingestion_adhoc schema.
When this is the case, the sheet_url and named_range must be passed in the params.
Also remember to share the new sheet with data-service-account-deel-com@data-platform-458309.iam.gserviceaccount.com
"""
from datetime import datetime
from airflow.decorators import dag, task
from applications.read_google_sheets.utils import dag_default_args, ingest_google_sheet, ingestion_configs, raw_db
from deel_custom_packages.utils.os_utils import get_current_folder_name
import logging


dag_params = {
    "params": {
        "table_name": None,
        "sheet_url": None,
        "named_range": None,
    }
}
default_args = {**dag_default_args, **dag_params}
adhoc_ingestion_schema = "google_sheets_inhouse_ingestion_adhoc"


@dag(
    dag_id=get_current_folder_name(),
    default_args=default_args,
    max_active_runs=1,
    start_date=datetime(2025, 4, 10),
    tags=["gsheet_ingestion", "adhoc"],
    schedule_interval=None,
    catchup=False,
    doc_md=__doc__

)
def main():

    @task
    def start_task():
        logging.info("Starting google sheet ingestion workflow")

    @task
    def get_configs(**kwargs):
        passed_table_name = kwargs["params"]["table_name"].lower()
        if passed_table_name is None:
            raise Exception("Invalid input, missing table_name")
        existing_ingestions = []
        adhoc_ingestions = []
        if passed_table_name in [config["table_name"] for config in ingestion_configs]:
            config = [config for config in ingestion_configs if config["table_name"] == passed_table_name][0]
            existing_ingestions.append(config)
        else:
            if kwargs["params"]["sheet_url"] is None or kwargs["params"]["named_range"] is None:
                raise Exception(f"Invalid input, missing sheet_url or named_range for new table: {passed_table_name}")
            adhoc_ingestions.append({
                "table_name": passed_table_name,
                "sheet_url": kwargs["params"]["sheet_url"],
                "named_range": kwargs["params"]["named_range"],
                "database": raw_db,
                "schema": adhoc_ingestion_schema,
                "owner": "data_platform",
            })

        return existing_ingestions or adhoc_ingestions

    @task()
    def load_gsheet_to_snowflake(**kwargs):
        config = kwargs["config"][0]
        print(config)
        ingest_google_sheet(**config)

    @task
    def end_task():
        logging.info("Finishing google sheet ingestion workflow.")

    start = start_task()
    config = get_configs()
    ops = load_gsheet_to_snowflake(config=config)
    end = end_task()

    start >> config >> ops >> end


main()
