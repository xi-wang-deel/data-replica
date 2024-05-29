from airflow.decorators import dag, task
from datetime import datetime
from deel_custom_packages.utils.aws_utils import download_file_from_s3
from deel_custom_packages.utils.os_utils import get_current_folder_name
import logging
import os


@dag(dag_id=get_current_folder_name(), schedule_interval=None, start_date=datetime(2024, 5, 1), catchup=False)
def download_file_from_s3_dag():

    @task
    def download_manifest():
        dbt_path = os.getenv("DBT_TARGET_PATH")
        try:
            logging.info(os.listdir(dbt_path))
        except FileNotFoundError:
            logging.info("folder does not exist")
        s3_key = "airflow/dags/dbt/target/manifest.json"
        local_path = dbt_path + "/manifest.json"
        logging.info(f"downloading file from {s3_key} to {local_path}")
        download_file_from_s3(s3_key=s3_key, local_path=local_path)
        logging.info(os.listdir(dbt_path))

    download_manifest()


dag = download_file_from_s3_dag()
