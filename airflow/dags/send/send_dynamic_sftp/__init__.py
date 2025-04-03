from airflow import AirflowException
from airflow.decorators import dag, task
from airflow.utils.dag_parsing_context import get_parsing_context
from datetime import timedelta, datetime
from deel_custom_packages.utils.airflow_utils import is_prod, write_dict_csv
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.sftp_utils import SFTPClient, FTPClient
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import execute_query
import glob
import json
import logging
import os
import yaml

log = logging.getLogger("airflow.task")


DAG_PREFIX = "send"
DAG_SUFFIX = "sftp"
ROLE = "UNLOADER" if is_prod() else "PLATFORM_DEVELOPER"
WAREHOUSE = "INTEGRATIONS" if is_prod() else "DEV"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, "r") as file:
    configs = yaml.safe_load(file)

for config in configs:
    name = config["name"]
    dag_id = f"{DAG_PREFIX}_{name}_{DAG_SUFFIX}"
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue
    # create required args
    owner = config["owner"]
    schedule_interval = config["schedule_interval"] if is_prod() else None
    description = config["description"]
    query_path = config["query_path"]
    secret = config["secret"]
    sftp_folder_name = config["sftp_folder_name"]
    file_prefix = config["file_prefix"]

    # optional args
    client_type = config.get("client", "sftp")
    date_format = config.get("date_format", "%Y-%m-%d-%H-%M-%S")
    append_date = config.get("append_date", True)

    default_args = {
        "owner": owner,
        "depends_on_past": False,
        "start_date": "2024-11-01",
        "retries": 1,
        "on_failure_callback": slack.send_dag_failure_alert,
        "retry_delay": timedelta(minutes=1),
    }

    @dag(
        dag_id=dag_id,
        schedule_interval=schedule_interval,
        max_active_runs=1,
        catchup=False,
        tags=["sftp", "dynamic", "dynamic_send_sftp_dag"],
        default_args=default_args,
        description=description,
    )
    def main():
        @task
        def start_task():
            """
            Dummy task to mark the beginning of the dag
            """
            logging.info("starting DAG run...")

        @task
        def extract_and_upload(query_path: str, secret: str, execution_date: datetime):
            """
            Extracts data from Snowfake and sends it to SFTP
            """
            abs_query_path = os.path.join(current_dir, query_path)
            with open(abs_query_path, 'r') as query:
                query = query.read()
                result = execute_query(query, returns_results=True, role=ROLE, warehouse=WAREHOUSE)

            headers = list(result[0].keys())
            csv_data = {"headers": headers, "rows": result}
            file_with_date = f"{file_prefix}_{execution_date.strftime(date_format)}.csv"
            file_name = file_with_date if append_date else f"{file_prefix}.csv"

            local_file_path = write_dict_csv(file_name, csv_data)

            auth_credentials_str = Secrets.get_secret(secret)
            auth_credentials = json.loads(auth_credentials_str)
            file_name = os.path.basename(local_file_path)
            remote_file_path = os.path.join(sftp_folder_name, file_name)
            client = SFTPClient(**auth_credentials) if client_type == "sftp" else FTPClient(**auth_credentials)
            client.connect()
            client.test_connection()
            client.create_directory(sftp_folder_name)
            client.list_directories("/")
            client.upload_file(local_file_path=local_file_path, remote_file_path=remote_file_path)
            client.list_files(sftp_folder_name)
            client.close()

            pattern = f"/tmp/{file_prefix}*"
            files = glob.glob(pattern)

            for file_path in files:
                try:
                    os.remove(file_path)
                    log.info(f"Deleted: {file_path}")
                except FileNotFoundError:
                    log.info(f"File {file_path} not found. Skipping...")
                except Exception as e:
                    raise AirflowException(f"Failed to delete file {file_path}. Error: {e}")

        @task
        def end_task():
            """
            Dummy task to mark the end of the dag
            """
            logging.info("DAG run successfully.")

        (
            start_task()
            >> extract_and_upload(query_path=query_path, secret=secret)
            >> end_task()
        )

    main()
