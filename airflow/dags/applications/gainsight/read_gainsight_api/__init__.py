import pendulum
import logging

from datetime import datetime, timedelta

from airflow.decorators import task, task_group, dag
from airflow.exceptions import AirflowSkipException


from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from deel_custom_packages.operators.gainsight import GainsightApiOperator

from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 3, 5),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "params": {
        "date_from": pendulum.today(tz="UTC").subtract(days=3).strftime("%Y-%m-%d"),
        "date_to": pendulum.today(tz="UTC").strftime("%Y-%m-%d"),
        "page_size": 1000,
    },
    "concurrency": 1,
}

columns_dict = {
    "task": [
        "Gsid",
        "ModifiedDate",
    ],
    "cta": [
        "name",
        "Comments",
        "CompanyId",
        "ModifiedDate",
        "ModifiedById",
    ],
}

gainsight_endpoints = ["task", "cta", "successPlan", "activity"]

logger = logging.getLogger()

dag_docs = """
    **Read Gainsight Api DAG**

    This dag fetches the data for gainsight from API with following params

    1. date_from : date from where to start the data ingestion
    2. date_to : date where to end the data ingestion
"""


@dag(
    dag_id=get_current_folder_name(),  # read_gainsight_api
    schedule_interval="@daily" if is_prod() else None,
    tags=["gainsight", "api", "dbt"],
    default_args=default_args,
    max_active_runs=1,
    concurrency=1,
    doc_md=dag_docs,
    description="Fetch gainsight data and create data models",
    catchup=False,
)
def main():

    create_schema = SnowflakeOperator(
        task_id="create_schema",
        sql="ddl/create_schema.sql",
        snowflake_conn_id="snowflake_load_conn",
    )

    @task
    def end():
        logger.info("Finishing DAG execution.")

    task_groups = []

    for endpoint in gainsight_endpoints:

        @task_group(group_id=endpoint)
        def endpoint_tasks():

            extract = GainsightApiOperator(
                task_id="fetch",
                endpoint_type=endpoint,
                columns_list=(
                    columns_dict.get(endpoint)
                    if endpoint in columns_dict
                    else columns_dict["task"]
                ),
                date_from="{{ params.date_from }}",
                date_to="{{ params.date_to }}",
                page_size="{{ params.page_size }}",
            )

            @task
            def stage(sql_command: str = None, **context):
                if sql_command:
                    logger.info(
                        "Data found from Gainsight API, going to run Snowflake load."
                    )
                    SnowflakeOperator(
                        task_id="stage",
                        snowflake_conn_id="snowflake_load_conn",
                        sql=sql_command,
                    ).execute(context)
                else:
                    logger.info(
                        "There is no data coming from Gainsight API to process. Skiping Snowflake load."
                    )
                    raise AirflowSkipException("Data not available for processing")

            stage(extract.output)

        task_groups.append(endpoint_tasks())

    create_schema >> task_groups >> end()


dag = main()
