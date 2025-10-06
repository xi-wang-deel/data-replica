from airflow import AirflowException
from airflow.decorators import dag, task
from airflow.utils.dag_parsing_context import get_parsing_context
from dag_owners.owners import get_owner
from datetime import timedelta, datetime
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.airflow_utils import is_prod, write_dict_csv, encrypt_file
from deel_custom_packages.utils.aws_utils import Secrets, S3Interface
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
DB = "OUTBOUND_INTEGRATIONS" if is_prod() else "DEV_OUTBOUND_INTEGRATIONS"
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
    schema = config["schema"]
    table = config["table"]
    secret = config["secret"]
    sftp_folder_name = config["sftp_folder_name"]
    file_prefix = config["file_prefix"]

    # optional args
    client_type = config.get("client", "sftp")
    date_format = config.get("date_format", "%Y-%m-%d-%H-%M-%S")
    append_date = config.get("append_date", True)
    data_filters = config.get("data_filters", [])
    file_delimeter = config.get("file_delimeter", ",")
    encrypt_data = config.get("encrypt_data", False)
    dbt_command = config.get("dbt_command", None)
    exclude_columns = config.get("exclude_columns", [])
    sftp_include_date_folder = config.get("sftp_include_date_folder", False)

    default_args = {
        "owner": get_owner(owner),
        "depends_on_past": False,
        "start_date": "2024-11-01",
        "retries": 1,
        "on_failure_callback": slack.send_dag_failure_alert,
        "retry_delay": timedelta(minutes=1),
        "params": {
            "is_test": False,
        },
    }

    @dag(
        dag_id=dag_id,
        schedule_interval=schedule_interval,
        max_active_runs=1,
        catchup=False,
        tags=["sftp", "dynamic", "dynamic_send_sftp_dag", "customer-data-product"],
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

        @task.branch
        def dbt_command_check(**kwargs):
            """
            Decides whether to run a dbt command
            """
            log.info("Checking if to run dbt before executing query")
            if dbt_command:
                log.info("dbt command found. Preparing dbt run")
                return "run_dbt"
            else:
                log.info("No dbt command to run. Skipping dbt")
                return "skip_dbt"

        @task
        def skip_dbt():
            """
            Dummy task to skip dbt command
            """
            logging.info("Skipping dbt command...")

        run_dbt = DbtCoreOperator(
            task_id="run_dbt",
            dbt_command=dbt_command,
        )

        @task(trigger_rule="one_success")
        def extract_and_upload(
            schema: str,
            table: str,
            data_filters: list,
            exclude_columns: list,
            secret: str,
            s3_folder_name: str,
            sftp_folder_name: str,
            sftp_include_date_folder: bool,
            **kwargs
        ):
            """
            Extracts data from Snowfake and sends it to SFTP
            Uploading to S3 and cleaning up the local files is also done here since the file is only available to the
            current airflow worker.
            """
            if exclude_columns:
                exclude_columns_str = ", ".join(exclude_columns)
                select_clause = f"select * exclude({exclude_columns_str})"
            else:
                select_clause = "select *"

            if data_filters:
                data_filters = " and ".join(data_filters)
                query = f"{select_clause} from {DB}.{schema}.{table} where {data_filters}"
            else:
                query = f"{select_clause} from {DB}.{schema}.{table}"

            result = execute_query(query, returns_results=True, role=ROLE, warehouse=WAREHOUSE)

            if len(result) == 0:
                raise RuntimeError(
                    "There is no data to export. Please check the query or the data filters."
                )

            headers = list(result[0].keys())
            csv_data = {"headers": headers, "rows": result}
            file_with_date = f"{file_prefix}_{datetime.now().strftime(date_format)}.csv"
            file_name = file_with_date if append_date else f"{file_prefix}.csv"

            auth_credentials_str = Secrets.get_secret(secret)
            auth_credentials = json.loads(auth_credentials_str)

            local_file_path = write_dict_csv(filename=file_name, data=csv_data, delimeter=file_delimeter)
            if encrypt_data:
                log.info("Encrypting file...")
                if "pub_encrypt_key" not in auth_credentials:
                    raise AirflowException("pub_encrypt_key not found in auth_credentials. Required for encryption.")
                public_key_str = auth_credentials["pub_encrypt_key"]
                local_file_path = encrypt_file(file_path=local_file_path, public_key_str=public_key_str)

            file_name = os.path.basename(local_file_path)
            if sftp_include_date_folder:
                sftp_folder_name = os.path.join(sftp_folder_name, datetime.now().strftime("%Y-%m-%d"))
            remote_file_path = os.path.join(sftp_folder_name, file_name)
            client = SFTPClient(**auth_credentials) if client_type == "sftp" else FTPClient(**auth_credentials)
            client.connect()
            client.test_connection()
            client.create_directory(sftp_folder_name)
            log.info(f"Uploading {file_name} to {remote_file_path}")
            client.upload_file(local_file_path=local_file_path, remote_file_path=remote_file_path)

            if kwargs["params"]["is_test"]:
                log.info("Test mode is enabled. Deleting uploaded file and skipping S3 upload.")
                log.info(f"S3 file upload would be exports/sftp/{s3_folder_name}/{datetime.now().strftime('%Y%m%d')}")
                client.delete_file(remote_file_path)
            else:
                # uploading to s3 for audit purposes
                log.info("Uploading exported file to S3 for audit purposes.")
                s3 = S3Interface()
                s3.write(
                    file_path=local_file_path,
                    key_folder=f"exports/sftp/{s3_folder_name}/{datetime.now().strftime('%Y%m%d')}"
                )
            client.list_files(sftp_folder_name)
            client.close()

            # Clean up local files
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

        extract_and_sftp_upload = extract_and_upload(
            schema=schema,
            table=table,
            data_filters=data_filters,
            exclude_columns=exclude_columns,
            secret=secret,
            s3_folder_name=dag_id,
            sftp_folder_name=sftp_folder_name,
            sftp_include_date_folder=sftp_include_date_folder,
        )

        (
            start_task()
            >> dbt_command_check()
            >> [run_dbt, skip_dbt()]
            >> extract_and_sftp_upload
            >> end_task()
        )

    main()
