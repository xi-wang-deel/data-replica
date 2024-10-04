import logging
import os
import json
from datetime import datetime

from airflow.models import Variable
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.airflow_utils import write_dict_csv
from deel_custom_packages.utils.snowflake_utils import (
    get_table_column_names,
    add_column,
)
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name


def main():
    file_limit = int(Variable.get("DATADOG_FILES_READ_LIMIT", "100"))
    s3_prefix = Variable.get("DATADOG_FILES_S3_PREFIX", "staging/datadog")
    s3_v2_prefix = Variable.get("DATADOG_V2_FILES_S3_PREFIX", "staging/datadog_v2")
    s3 = S3Interface("deel-data")

    s3_keys_list_v1 = s3.get_keys_list(prefix=s3_prefix, max_items=file_limit)
    s3_keys_list_v2 = s3.get_keys_list(prefix=s3_v2_prefix, max_items=file_limit)

    s3_keys_list = s3_keys_list_v1 + s3_keys_list_v2
    logging.info(s3_keys_list)

    if s3_prefix in s3_keys_list:
        s3_keys_list.remove(s3_prefix)
    if s3_prefix + "/" in s3_keys_list:
        s3_keys_list.remove(s3_prefix + "/")

    logging.info("S3 Keys")
    logging.info(s3_keys_list)
    final_dict_list = []
    column_list = set()
    for key in s3_keys_list:
        if len(key.rsplit("/", 1)) > 1:
            folder = key.rsplit("/", 1)[0]
            filename = key.rsplit("/", 1)[1]
            fx = s3.read(folder, filename)
            temp_result, column_list = get_json(fx, column_list)
            final_dict_list.extend(temp_result)

    logging.info("Dictionary Created")

    column_list = list(column_list)
    data = {"headers": column_list, "rows": final_dict_list}

    existing_columns = get_table_column_names(
        os.getenv("SNOWFLAKE_RAW_DB"), "api", "RAW_DATADOG_LOGS"
    )

    if existing_columns:
        missing_cols = [
            col for col in column_list if col.upper() not in existing_columns
        ]
        for col in missing_cols:
            add_column(os.getenv("SNOWFLAKE_RAW_DB"), "api", "RAW_DATADOG_LOGS", col)

    csv_files = [write_dict_csv("RAW_DATADOG_LOGS.csv", data)]

    logging.info("File Created")

    # Save and load into Snowflake

    sql_command = prep_copy_file(s3, csv_files, "datadog_logs", do_truncate=False)

    logging.info("File Uploaded to S3")

    s3.remove_files(keys=s3_keys_list)

    logging.info("Remove original file from S3")

    return sql_command


def get_json(data_str: str, column_list: set, api_version: str = "v1"):

    final_list = []
    for x in data_str.split("\n"):
        if x:
            fx = json.loads(x)
            fx["api_version"] = api_version
            final_list.append(fx)
            for key in fx.keys():
                column_list.add(key)

    return final_list, column_list


default_args = {
    "owner": get_owner("data_platform"),
    "start_date": datetime(2023, 1, 4),
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # read_datadog_logs
    schedule_interval="*/30 * * * *" if is_prod() else None,
    tags=["api", "datadog", "s3"],
    default_args=default_args,
    max_active_runs=1,
    description="Load datadog logs from s3 location",
    catchup=False,
)

extract = PythonOperator(task_id="read_logs", dag=dag, python_callable=main)

load = SnowflakeOperator(
    task_id="stage_data",
    snowflake_conn_id="snowflake_load_conn",
    sql="{{ task_instance.xcom_pull(task_ids='read_logs') }}",
    dag=dag,
)

extract >> load
