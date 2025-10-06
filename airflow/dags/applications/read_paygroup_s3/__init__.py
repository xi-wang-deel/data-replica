"""
This DAG gets data from Paygroup S2 bucket and writes it to Snowflake.
Key features of the ingestion \n
    - The csv file lives in root folder of astute-reports-591022772026 bucket
    - The DAG takes a date parameter which defaults to current_date
    - The files are named management_operations_report_{date}.csv
    - We expect a file every day at midnight UTC.
    - We start poking for the file from 1am to 5am at hourly intervals, and if not fould, the DAG fails
    - To process the file, we append a column file_date which corresponds to the date on the file name
    - We then ingest into our s3 and copy into snowflake from the stage.
"""
from datetime import datetime, timedelta
from airflow.decorators import dag, task
from airflow.providers.amazon.aws.sensors.s3 import S3KeySensor
from dag_owners.owners import get_owner
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file
from deel_custom_packages.utils.airflow_utils import log, write_dict_csv, is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    drop_table,
    load_delta_table,
    insert_delta_data,
    add_new_api_cols,
)
from io import StringIO
import csv
import os
import pendulum


bucket_name = "astute-reports-591022772026"
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
schema = "api"
table_name = "pyg_management_operations_report"
delta_table_cols = {
    "portal": "varchar",
    "region_code": "varchar",
    "num_entities": "varchar",
    "employees": "varchar",
    "file_date": "DATE",
}
airflow_audit_cols = {
    "_audit_created_date": "TIMESTAMP_TZ",
    "_audit_created_by": "VARCHAR",
}
main_table_cols = {**delta_table_cols, **airflow_audit_cols}

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 7, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
    "params": {
        "start_date": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "end_date": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
    },
}


@dag(
    dag_id=get_current_folder_name(),  # read_paygroup_s3
    schedule_interval="0 1 * * *" if is_prod() else None,
    tags=["s3", "paygroup"],
    default_args=default_args,
    description="Read Paygroup Management Operations Report from Paygroup S3 Bucket",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
    doc_md=__doc__,
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    @task
    def poke_s3_file(**context):
        normal_run = context["params"]["start_date"] == context["params"]["end_date"]
        if normal_run:
            file_date = context["params"]["end_date"]
            file_name = f"management_operations_report_{file_date}.csv"
            s3_sensor = S3KeySensor(
                task_id="check_for_s3_file",
                bucket_name=bucket_name,
                bucket_key=file_name,
                aws_conn_id="s3_conn",
                poke_interval=3600,
                timeout=4 * 3600,
            )

            return s3_sensor.execute(context=context)

        else:
            log.info("running a backfill, not going to poke for files")

    @task
    def get_data(**context):
        """
        Get data from paygroup S3 bucket, copy to out bucket's stagin folder and return sql copy statement
        """
        data = []
        start_date = datetime.strptime(context["params"]["start_date"], "%Y-%m-%d")
        end_date = datetime.strptime(context["params"]["end_date"], "%Y-%m-%d")

        current_date = start_date
        while current_date <= end_date:
            file_date = current_date.strftime("%Y-%m-%d")
            log.info(f"getting the file for {file_date}")
            file_name = f"management_operations_report_{file_date}.csv"
            S3Conn = S3Interface(bucket_name=bucket_name)
            s3_object = S3Conn.get_key(key=file_name, bucket_name=bucket_name)
            csv_content = s3_object.get()["Body"].read().decode("utf-8")
            csv_dict = csv.DictReader(StringIO(csv_content))
            daily_data = [{**row, "file_date": file_date} for row in csv_dict]
            data += daily_data
            current_date += timedelta(days=1)

        csv_headers = list({key for dat in data for key in dat.keys()})
        csv_files = [
            write_dict_csv(
                f"{table_name}_delta.csv",
                {"headers": csv_headers, "rows": data}
            )
        ]
        log.info(csv_files)
        deel_s3 = S3Interface()

        # Upload files to S3 and remove them from local storage
        sql_copy = prep_copy_file(deel_s3, csv_files, table_name, do_truncate=False, wipe_local_files=True)

        context["ti"].xcom_push(key="sql_copy", value=sql_copy)
        context["ti"].xcom_push(key="csv_headers", value=csv_headers)

        return

    @task
    def create_main_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=table_name,
            cols_dict=main_table_cols,
            role=role,
        )

        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=table_name,
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers",
            role=role,
        )

    @task
    def create_delta_table(ti):
        create_table(
            db=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            cols_dict=delta_table_cols,
            drop_first=True,
            role=role,
        )

        add_new_api_cols(
            ti=ti,
            database=raw_db,
            schema=schema,
            table_name=f"{table_name}_delta",
            csv_headers_task="get_data",
            csv_headers_xcom_key="csv_headers",
            role=role,
        )

    @task
    def load_delta(ti):
        load_delta_table(task_id="get_data", ti=ti, key="sql_copy", role=role, warehouse=warehouse)

    @task
    def merge_data():
        insert_delta_data(db=raw_db, table_name=table_name, unique_key="file_date", role=role, warehouse=warehouse)

    @task
    def drop_delta():
        drop_table(db=raw_db, schema=schema, table_name=f"{table_name}_delta", role=role, warehouse=warehouse)

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task successfully")

    (
        start_task()
        >> poke_s3_file()
        >> get_data()
        >> [create_main_table(), create_delta_table()]
        >> load_delta()
        >> merge_data()
        >> drop_delta()
        >> end_task()
    )


main()
