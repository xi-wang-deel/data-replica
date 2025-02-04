import logging
import os
import json
from datetime import datetime
import pendulum
from dateutil import rrule

from airflow.models import Variable
from airflow.decorators import dag, task, task_group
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
    s3 = S3Interface("deel-data")

    s3_keys_list = s3.get_keys_list(prefix=s3_prefix, max_items=file_limit)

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

    # Upload files to S3 and remove  them from local storage
    sql_command = prep_copy_file(
        s3,
        csv_files,
        "datadog_logs",
        do_truncate=False,
        wipe_local_files=True
    )

    logging.info("File Uploaded to S3")

    s3.remove_files(keys=s3_keys_list)

    logging.info("Remove original file from S3")

    return sql_command


def generate_dates(start_date, end_date):
    start_date = datetime.strptime(start_date, "%Y-%m-%d")
    end_date = datetime.strptime(end_date, "%Y-%m-%d")
    return [
        dt.strftime("%Y-%m-%d")
        for dt in list(rrule.rrule(rrule.DAILY, dtstart=start_date, until=end_date))
    ]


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
    "params": {
        "date_from": pendulum.today(tz="UTC").subtract(days=1).strftime("%Y-%m-%d"),
        "date_to": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "force_load": False,
    },
    "on_failure_callback": slack.send_dag_failure_alert,
}


@dag(
    dag_id=get_current_folder_name(),  # read_datadog_logs
    schedule_interval="*/30 * * * *" if is_prod() else None,
    tags=["api", "datadog", "s3"],
    default_args=default_args,
    max_active_runs=1,
    user_defined_macros={
        "generate_dates": generate_dates,
    },
    description="Load datadog logs from s3 location",
    catchup=False,
)
def read_datadog_logs():

    @task
    def start():
        logging.info("Starting DAG execution.")

    @task
    def end():
        logging.info("Finishing DAG execution.")

    @task_group(group_id="api_logs_v1")
    def api_logs_v1():
        @task
        def read_v1_logs():
            return main()

        load = SnowflakeOperator(
            task_id="stage_v1_data",
            snowflake_conn_id="snowflake_load_conn",
            sql="{{ task_instance.xcom_pull(task_ids='api_logs_v1.read_v1_logs') }}",
        )
        read_v1_logs() >> load

    @task_group(group_id="api_logs_v2")
    def api_logs_v2():

        deel_api_datadog_bucket = Variable.get("S3_DEEL_API_LOGS_BUCKET")

        # TODO: Move all these if to Airflow Variables
        api_logs_v2_params = {
            'warehouse': 'LOADING' if is_prod() else 'DEV',
            'role': 'LOADER' if is_prod() else 'DEVELOPER',
            'database': 'RAW' if is_prod() else 'DEV_RAW',
            'stage_url': f's3://{deel_api_datadog_bucket}/staging/datadog_v2/',
            'storage_integration': "S3_DEEL_DATA_INTEG" if is_prod() else "S3_DEEL_DATA_INTEG_DEV",
            'stage': 's3_datadog_stage',
            'schema': 'API',
            'table': 't_datadog_v2_logs'
        }

        create_schema = SnowflakeOperator(
            task_id="create_schema",
            snowflake_conn_id="snowflake_load_conn",
            sql="sql/api_logs/create_schema.sql",
            params=api_logs_v2_params
        )

        load_v2 = SnowflakeOperator(
            task_id="load_v2_data",
            snowflake_conn_id="snowflake_load_conn",
            sql="sql/api_logs/load_datadog.sql",
            params=api_logs_v2_params
        )

        create_schema >> load_v2

    @task_group(group_id="demo_api_logs_v2")
    def demo_api_logs_v2():

        deel_demo_api_datadog_bucket = Variable.get("S3_DEEL_DEMO_API_LOGS_BUCKET")

        demo_api_logs_params = {
            'warehouse': 'LOADING' if is_prod() else 'DEV',
            'role': 'LOADER' if is_prod() else 'DEVELOPER',
            'database': 'RAW' if is_prod() else 'DEV_RAW',
            'storage_integration': "s3_deel_api_demo",
            'stage_url': f's3://{deel_demo_api_datadog_bucket}/staging/datadog_v2/',
            'stage': 's3_deel_api_demo_stage',
            'schema': 'DATA_DOG',
            'table': 'deel_demo_api_logs_v2'
        }

        create_demo_api_schema = SnowflakeOperator(
            task_id="create_demo_api_schema",
            snowflake_conn_id="snowflake_load_conn",
            sql="sql/demo_api_logs/create_schema.sql",
            params=demo_api_logs_params
        )

        load_demo_api_data = SnowflakeOperator(
            task_id="load_demo_api_data",
            snowflake_conn_id="snowflake_load_conn",
            sql="sql/demo_api_logs/load_datadog.sql",
            params=demo_api_logs_params
        )

        create_demo_api_schema >> load_demo_api_data

    start_task = start()
    end_task = end()

    start_task >> api_logs_v1() >> end_task
    start_task >> api_logs_v2() >> end_task
    start_task >> demo_api_logs_v2() >> end_task


read_datadog_logs()
