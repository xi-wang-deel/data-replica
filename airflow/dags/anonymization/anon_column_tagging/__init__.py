from datetime import datetime, timedelta
from airflow.decorators import dag, task
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_task_failure_alert,
)
from deel_custom_packages.utils.snowflake_utils import execute_query
import os
import logging
import yaml


ROLE = "LOADER"
default_args = {
    "owner": "Martin",
    "depends_on_past": False,
    "start_date": datetime(2024, 3, 1),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, 'column_policy_config.yaml')
with open(abs_config_path, 'r') as file:
    column_policies = yaml.safe_load(file)


@dag(
    dag_id=get_current_folder_name(),  # anon_column_tagging
    schedule_interval=None,
    tags=["anonymization"],
    default_args=default_args,
    description="Tag columns required for PII processing",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
    on_failure_callback=send_task_failure_alert,
)
def anon_column_tagging():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        logging.info("Preparing to tag PII and UII columns")

    @task
    def create_tag():
        """
        create the tag in the raw DB
        """
        for db in column_policies["databases"]:
            queries = []
            queries.append(f"use database {db['name']}")
            extra_queries = [
                "create tag if not exists anon_policy",
                """
                alter tag anon_policy add allowed_values
                'pii',
                'uii',
                'no_pii',
                'internal_pii',
                'internal_uii'
                """,
            ]
            queries.extend(extra_queries)
            execute_query(queries, role=ROLE)

    @task
    def tag_columns():
        """
        Tag columns with the relevant policy
        """

        for db in column_policies["databases"]:
            queries = []
            queries.append(f"use database {db['name']}")
            for schema in db["schemas"]:
                for table in schema['tables']:
                    for column in table['columns']:
                        queries.append(
                            f"""
                            alter table {db["name"]}.{schema["name"]}.{table["name"]}
                            modify column {column["name"]}
                            set tag anon_policy = '{column["policy"]}';
                            """
                        )
                execute_query(queries, role=ROLE)

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        logging.info("Columns successfully tagged")

    start_task() >> create_tag() >> tag_columns() >> end_task()


anon_column_tagging()
