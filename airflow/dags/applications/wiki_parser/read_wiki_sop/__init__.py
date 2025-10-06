from datetime import datetime, timedelta
import logging

from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from dag_owners.owners import get_owner
from airflow.decorators import dag, task, task_group
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack

from deel_custom_packages.operators.dbt import DbtCoreOperator

from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, dbt_post_execution_callback
from applications.wiki_parser.wiki_parsing_utils import (
    convert_html_to_json_with_relationship,
)
from deel_custom_packages.utils.airflow_utils import is_prod

log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 8, 25),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "concurrency": 1,
}


@dag(
    dag_id=get_current_folder_name(),  # read_wiki_sop
    schedule_interval="@daily" if is_prod() else None,
    description="This dag fetches the data for SOP from SF and parses the html",
    catchup=False,
    max_active_runs=1,
    concurrency=1,
    tags=["wiki", "parsing", "daily"],
    default_args=default_args,
    render_template_as_native_obj=True,
    doc_md="README.md",
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting DAG run...")

    create_schema = SnowflakeOperator(
        task_id="create_schema",
        sql="ddl/create_schema.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    @task_group(
        group_id="wiki_processing",
        tooltip="This task group is responsible for parsing and loading wiki page into SF",
    )
    def wiki_processing():

        load_wiki_sop = SnowflakeOperator(
            task_id="load_wiki_sop",
            sql="sql/load_wiki_sop.sql",
            snowflake_conn_id="snowflake_load_conn",
        )

        @task
        def load_json():
            """
            Task to parse page
            """
            convert_html_to_json_with_relationship()
            log.info("load_json run successfully.")

        dbt_build = DbtCoreOperator(
            task_id="dbt_build",
            dbt_command=f"dbt --use-experimental-parser build -s tag:dbt_wiki {DBT_CONFIG}",
            on_failure_callback=dbt_post_execution_callback,
            on_success_callback=dbt_post_execution_callback
        )

        load_json() >> load_wiki_sop >> dbt_build

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    (start_task() >> create_schema >> wiki_processing() >> end_task())


main()
