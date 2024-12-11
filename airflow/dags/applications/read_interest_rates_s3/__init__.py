import os
import datetime
import logging
from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import execute_query, drop_table


log = logging.getLogger("airflow.task")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
schema = "API"
table_name = "interest_rates"
table_name_delta = f"{table_name}_delta"
current_dir = os.path.dirname(os.path.abspath(__file__))
load_query_path = os.path.join(current_dir, "sql/load_query.sql")
delta_validation_query_path = os.path.join(current_dir, "sql/delta_validation.sql")

with open(load_query_path, 'r') as query:
    load_query = query.read()

with open(delta_validation_query_path, 'r') as query:
    delta_validation_query = query.read()

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 8, 13),
    "email": ["trevor.pahigian@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}


@dag(
    dag_id=get_current_folder_name(),  # read_interest_rates_s3
    schedule_interval="@weekly",
    tags=["interest_rates", "ingestion", "s3"],
    default_args=default_args,
    description="DAG for runs once a week",
    catchup=False,
    max_active_runs=1,
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    interest_rates_delta = SnowflakeOperator(
        task_id="load_exchange_rates_delta",
        snowflake_conn_id="snowflake_load_conn",
        database=raw_db,
        schema=schema,
        sql=load_query.format(raw_db=raw_db, table_name=table_name_delta),
    )

    @task
    def validate_delta():
        query = delta_validation_query.format(raw_db=raw_db, table_name=table_name_delta)
        is_valid_qry = execute_query(
            query=query,
            role=role,
            warehouse=warehouse,
            returns_results=True
        )
        is_valid = is_valid_qry[0]["IS_VALID"]
        if not is_valid:
            raise Exception("Delta data is invalid, run the query above to debug.")
        else:
            log.info("Delta data is valid, proceeding to load main table.")

    interest_rates = SnowflakeOperator(
        task_id="load_exchange_rates",
        snowflake_conn_id="snowflake_load_conn",
        database=raw_db,
        schema=schema,
        sql=load_query.format(raw_db=raw_db, table_name=table_name),
    )

    @task
    def drop_delta_table():
        drop_table(db=raw_db, schema=schema, table_name=table_name_delta, role=role, warehouse=warehouse)

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task")

    start_task() >> interest_rates_delta >> validate_delta() >> interest_rates >> drop_delta_table() >> end_task()


main()
