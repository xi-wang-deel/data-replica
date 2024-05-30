from airflow.decorators import dag, task
from datetime import datetime
from deel_custom_packages.utils.aws_utils import download_file_from_s3
from deel_custom_packages.utils.os_utils import get_current_folder_name
import logging
import os


default_args = {
    "owner": "Martin",
    "depends_on_past": False,
    "start_date": datetime(2024, 5, 1),
    "params": {
        "s3_path": "airflow/dags/dbt/target/",
        "file_name": "manifest.json",
        "local_path": "/",
        "wait_time_seconds": 30,
        "max_api_retry": 5,
    },
}


@dag(
    dag_id=get_current_folder_name(),
    schedule_interval=None,
    start_date=datetime(2024, 5, 1),
    catchup=False,
    default_args=default_args,
)
def download_file_from_s3_dag():

    @task
    def download_manifest(**kwargs):
        dbt_path = os.getenv("DBT_TARGET_PATH")
        try:
            logging.info(os.listdir(dbt_path))
        except FileNotFoundError:
            logging.info("folder does not exist")
        s3_path = kwargs["params"]["s3_path"]
        local_path = dbt_path + kwargs["params"]["local_path"]
        file_name = kwargs["params"]["file_name"]
        local_file_path = local_path + file_name
        logging.info(f"downloading file {file_name} from {s3_path} to {local_path}")
        download_file_from_s3(s3_path=s3_path, local_path=local_path, file_name=file_name)
        logging.info(os.listdir(dbt_path))
        with open(local_file_path, 'r') as file:
            file_contents = file.read()
            logging.info(f"Contents of the file {local_path}:\n{file_contents}")

    download_manifest()


dag = download_file_from_s3_dag()
