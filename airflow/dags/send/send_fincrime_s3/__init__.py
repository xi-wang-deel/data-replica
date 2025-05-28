import os
from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.empty import EmptyOperator
from airflow.utils.task_group import TaskGroup
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from send.send_fincrime_s3.utils.send_fincrime_s3_utils import (
    TABLES_TO_EXPORT,
    extract_delta,
    clean_s3_location,
)
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2023, 10, 25),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 0,
    "retry_delay": timedelta(minutes=1),
    "sla": timedelta(minutes=120),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # send_fincrime_s3
    schedule_interval="30 3 * * *",  # every day at 3:30 UTC
    tags=["fincrime", "outbound", "extraction", "s3_dump", "daily"],
    default_args=default_args,
    description="Daily dag to unload",
    max_active_runs=1,
    catchup=False,
)

start = EmptyOperator(task_id="start", dag=dag)
end = EmptyOperator(task_id="end", dag=dag)
for table, configs in TABLES_TO_EXPORT.items():
    group_name = f"unload_{table}"
    with TaskGroup(group_id=group_name, dag=dag) as tg:
        extract_task_id = f"Extract_{table}"
        extract_delta_table = PythonOperator(
            dag=dag,
            task_id="extract_data",
            python_callable=extract_delta,
            provide_context=True,
            op_kwargs={
                "start_date": "{{ data_interval_start | ds }}",
                "end_date": "{{ data_interval_end | ds }}",
                "table_name": table,
                "file_size": configs.get("file_size", 10485760),
                "single_file": configs.get("single_file", False),
            },
            retries=1,
        )

        unload_to_s3 = SnowflakeOperator(
            dag=dag,
            task_id="unload_to_s3",
            sql=f"{{{{ti.xcom_pull('{group_name}.extract_data')}}}}",
            snowflake_conn_id="snowflake_load_conn",
            database=os.getenv("SNOWFLAKE_RAW_DB", "DEV_RAW"),
            schema="API",
            execution_timeout=timedelta(minutes=60),
        )
        if not configs.get("is_delta", False):
            cleanup_s3 = PythonOperator(
                task_id="cleanup_s3",
                python_callable=clean_s3_location,
                op_kwargs={
                    "s3_path": configs.get("s3_path"),
                    "table_name": table,
                },
                dag=dag,
                provide_context=True,
            )
            extract_delta_table >> cleanup_s3 >> unload_to_s3
        else:
            extract_delta_table >> unload_to_s3
    start >> tg >> end
