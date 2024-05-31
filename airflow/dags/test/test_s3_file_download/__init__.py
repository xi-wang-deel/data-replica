from airflow.decorators import dag, task
from datetime import datetime
from deel_custom_packages.utils.dbt_utils import download_latest_manifest
from deel_custom_packages.utils.os_utils import get_current_folder_name


default_args = {
    "owner": "Martin",
    "depends_on_past": False,
    "start_date": datetime(2024, 5, 1),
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
    def download_manifest():
        download_latest_manifest()

    download_manifest()


dag = download_file_from_s3_dag()
