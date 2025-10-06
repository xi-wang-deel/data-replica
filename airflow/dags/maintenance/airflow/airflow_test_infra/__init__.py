"""
This DAG runs operations that mimic most of the DAGs we have. The DAG runs the following operations:
- Testing API. We use the Simplesat API to get data and store in a temporary table. This tests API operators,writing to
 S3 bucket, and doing DB transactions.
- Testing DBT. We test refreshing a Fivetran connector and running `dbt commands`
- Testing Query execution. We test running queries and returning results
- Testing Secrets
"""
from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from airflow import AirflowException
from dag_owners.owners import get_owner
from deel_custom_packages.operators.infra_test_operator import InfraTestOperator
from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.dbt_utils import download_latest_manifest
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import (
    create_table,
    load_delta_table,
    insert_delta_data,
    drop_table,
    execute_query,
)
import logging
import os


log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
}


loading_warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")
querying_warehouse = os.getenv("SNOWFLAKE_RAW_WAREHOUSE", "AIRFLOW")
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
schema = "api"
test_data_delta_cols = {
    "id": "bigint not null primary key",
    "name": "varchar",
    "age": "integer",
    "refreshed_at": "timestamp_tz",
}
airflow_audit_cols = {
    "_audit_created_date": "timestamp_tz",
    "_audit_created_by": "varchar",
}
test_data_cols = {**test_data_delta_cols, **airflow_audit_cols}
dummy_data_table = "test_infra_table"


@dag(
    dag_id=get_current_folder_name(),
    schedule="@hourly" if is_prod() else None,
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Test that most of the Airflow infrastructure is working",
    doc_md=__doc__,
    tags=["maintenance", "test", "airflow", "infra"],
)
def main():

    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    @task_group
    def test_api():
        @task
        def get_data(**kwargs):
            get_simplesat_data = InfraTestOperator(
                task_id="get_data",
                dataset=dummy_data_table,
            )
            return get_simplesat_data.execute(kwargs)

        @task
        def create_main_table(ti):
            create_table(
                db=raw_db,
                schema=schema,
                table_name=dummy_data_table,
                cols_dict=test_data_cols,
                drop_first=True,
                role=role,
            )

        @task
        def create_delta_table(ti):
            create_table(
                db=raw_db,
                schema=schema,
                table_name=f"{dummy_data_table}_delta",
                cols_dict=test_data_delta_cols,
                drop_first=True,
                role=role,
            )

        @task
        def load_delta(ti):
            load_delta_table(task_id="test_api.get_data", ti=ti, key="sql_copy", warehouse=loading_warehouse, role=role)

        @task
        def merge_data():
            insert_delta_data(
                db=raw_db, table_name=dummy_data_table, unique_key="id", warehouse=loading_warehouse, role=role
                )

        @task
        def drop_delta():
            drop_table(
                db=raw_db, schema=schema, table_name=f"{dummy_data_table}_delta", warehouse=loading_warehouse, role=role
                )

        get_data() >> [create_main_table(), create_delta_table()] >> load_delta() >> merge_data() >> drop_delta()

    @task_group
    def test_dbt():

        @task
        def download_manifest():
            """
            Download manifest
            """
            download_latest_manifest()

        t_fivetran_refresh = CustomFivetranOperator(
            task_id="fivetran_refresh",
            fivetran_conn_id="fivetran_conn",
            connector_id="standstill_excepting",  # connector ID for fivetran_log
            deferrable=False,
            execution_timeout=timedelta(minutes=60),
        )

        t_dbt_debug = DbtCoreOperator(
            task_id="dbt_debug",
            dbt_command="dbt debug",
        )

        t_dbt_parse = DbtCoreOperator(
            task_id="dbt_parse",
            dbt_command="dbt parse",
        )

        download_manifest() >> t_fivetran_refresh >> t_dbt_debug >> t_dbt_parse

    @task_group
    def test_query_db():
        @task
        def run_query():
            query = "select table_name from raw.information_schema.tables limit 1"
            query_results = execute_query(query, returns_results=True, warehouse=querying_warehouse)

            return query_results

        @task
        def test_query_results(**context):
            ti = context["ti"]
            query_results = ti.xcom_pull(task_ids="test_query_db.run_query")
            if not query_results:
                raise AirflowException("Query produced no results")

        run_query() >> test_query_results()

    @task_group
    def test_secrets():
        @task
        def get_secrets_without_name(secret_id):
            retrieved_secret_value = Secrets.get_secret(secret_id=secret_id)
            if retrieved_secret_value == "ALL_IS_WELL":
                log.info("The secret is available and matches the expected value")
            else:
                raise AirflowException("The secret is unavailable or does not match the expected value")

        @task
        def get_secrets_with_name(secret_id, secret_name: str):
            retrieved_secret_value = Secrets.get_secret(secret_id=secret_id, secret_name=secret_name)
            if retrieved_secret_value == "ALL_IS_WELL":
                log.info("The secret is available and matches the expected value")
            else:
                raise AirflowException("The secret is unavailable or does not match the expected value")

        secret_ids = {
            "API_TEST_INFRA": "deel-data-platform-api",
            "SF_TEST_INFRA": "deel-data-platform-snowflake",
            "SFTP_TEST_INFRA": "deel-data-platform-sftp",
            "TEST_INFRA": "data/prod/doppler",
        }

        get_secrets_without_name.expand(secret_id=list(secret_ids.keys()))

        secret_params_with_name = [{"secret_id": k, "secret_name": v} for k, v in secret_ids.items()]
        get_secrets_with_name.expand_kwargs(secret_params_with_name)

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task successfully")

    start_task() >> [test_api(), test_dbt(), test_query_db(), test_secrets()] >> end_task()


main()
