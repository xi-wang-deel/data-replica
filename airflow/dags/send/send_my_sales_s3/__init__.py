import logging

from datetime import datetime

from airflow.decorators import dag, task, branch_task
from airflow.utils.task_group import TaskGroup
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow.providers.amazon.aws.operators.s3 import (
    S3DeleteObjectsOperator,
    S3ListOperator,
)
from dag_owners.owners import get_owner
from datetime import timedelta
from deel_custom_packages.utils.slack_utils import dag_failure_callback
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.airflow_utils import DatasetEnum
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.dbt_utils import (
    dbt_post_execution_callback,
)

from send.send_my_sales_s3.config import (
    OUTBOUND_INTEGRATIONS,
    RAW,
    STAGE,
    CONFIG,
    get_record_count_sql,
    get_unload_sql
)


log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
}


@dag(
    dag_id=get_current_folder_name(),  # send_my_sales_s3
    schedule=[DatasetEnum.DBT_CORE_DEEL_DATABASES__CHECK_DBT_EXECUTION.value],
    start_date=datetime(2025, 2, 27),
    on_failure_callback=dag_failure_callback,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Sends My Sales (for admin panel) to S3",
    tags=["send", "s3", "My Sales", "dataset"],
    render_template_as_native_obj=True,
    doc_md=(
        "This dag sends My Sales data to S3 to be used by the admin panel, "
        "for displaying comission data to sales reps. The DAG is triggered via dataset."
    ),
)
def main():

    @task
    def start_task():
        log.info("Starting the DAG")

    @task(trigger_rule="none_failed")
    def end_task():
        log.info("Ending the DAG")

    @task(trigger_rule="none_failed")
    def finish_unload():
        log.info("Finishing Data")

    dbt_build = DbtCoreOperator(
        task_id="dbt_build",
        dbt_command=f"dbt --use-experimental-parser build -s {' '.join(CONFIG.keys())}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback,
    )

    @branch_task()
    def validate_table_count(task_group: str, snowflake_results: list[dict], keep_files_if_empty: bool = False):
        """
        Branch task to check the record count in Snowflake tables.

        Args:
            task_group (str): The task group ID to which this task belongs.
            snowflake_results (list[dict]): Results from the Snowflake query.
            keep_if_empty (bool): If True, will not delete files if the source table is empty

        Returns:
            str: The task ID to execute next based on the record count.
        """

        logging.info("Checking record count in Snowflake tables")

        snowflake_results = snowflake_results[0]
        result_count = snowflake_results.get("RECORD_COUNT", 0)

        if result_count > 0:
            log.info(f"Table has {result_count} records, deleting existing files before proceeding.")
            return f"{task_group}.list_files_to_delete"
        elif not keep_files_if_empty:
            log.info("Table is empty, but there is no rule to keep files.")
            return f"{task_group}.list_files_to_delete"
        else:
            log.info("Table is empty, keeping files as per configuration.")
            return "end_task"

    tgs = []

    for table, config in CONFIG.items():

        group_id = f"{table}_s3_operations"

        with TaskGroup(group_id=group_id) as tg:

            files_to_delete = S3ListOperator(
                task_id="list_files_to_delete",
                bucket="{{ var.value.get('s3_bucket') }}",
                prefix=f"looker_exports/{config['s3_path']}/{table}*",
                aws_conn_id="s3_conn",
                apply_wildcard=True,
            )

            check_table_count = SnowflakeOperator(
                task_id="check_table_count",
                sql=get_record_count_sql(
                    table=table,
                    database=OUTBOUND_INTEGRATIONS,
                    schema=config["schema"]
                ),
                snowflake_conn_id="snowflake_load_conn",
                schema="API",
                database=RAW,
                do_xcom_push=True,
            )

            t_validate_table_count = validate_table_count(
                snowflake_results=f"{{{{ ti.xcom_pull(task_ids='{group_id}.check_table_count') }}}}",
                keep_files_if_empty=config.get("keep_files_if_empty", False),
                task_group=group_id
            )

            delete_files = S3DeleteObjectsOperator(
                task_id="delete_s3_objects",
                bucket="{{ var.value.get('s3_bucket') }}",
                keys=f"{{{{ ti.xcom_pull(task_ids='{group_id}.list_files_to_delete') }}}}",
                aws_conn_id="s3_conn",
            )

            unload_data = SnowflakeOperator(
                task_id="unload_data",
                sql=get_unload_sql(
                    table=table,
                    s3_path=config["s3_path"],
                    file_format=config["file_format"],
                    stage=STAGE,
                    db=OUTBOUND_INTEGRATIONS,
                    schema=config["schema"]
                ),
                snowflake_conn_id="snowflake_load_conn",
                schema="API",
                database=RAW,
            )

            check_table_count >> t_validate_table_count >> files_to_delete
            files_to_delete >> delete_files >> unload_data

        tgs.append(tg)

    start_task() >> dbt_build >> tgs >> end_task()


main()
