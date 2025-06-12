"""
This DAG gets the objects DDL statement from SF prod account and creates the same objects in SF dev account.
It also loads fake data into the created objects.
The accepted params are
    - Database - a single database e.g RAW
    - Schemas - A fully qualified list of schemas e.g RAW.API
    - Tables - A fully qualified list of tables e.g RAW.API.USERS
Note that in the params, lists are new lines separated.
When a database is supplied, the DAG will get all the schemas in the DB and return them to create mapped tasks for each.
When a list of schemas or tables is supplied, the DAG will create a mapped task for each of them.
"""

from datetime import datetime, timedelta
from airflow.decorators import dag, task
from airflow.operators.python import get_current_context
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import sf_prod_conn
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.snowflake import SnowflakeObjectSyncOperator, SnowflakeFakerOperator
import logging
import os


log = logging.getLogger("airflow.task")

raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
source_role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
target_role = source_role
source_warehouse = "LOADING" if is_prod() else "DEV"
target_warehouse = source_warehouse
schema = "api"
default_args = {
    "owner": get_owner("data_platform"),
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
    "params": {
        "database": None,
        "schemas": [],
        "tables": [],
        "rows_to_insert": 100,
        "insert_method": "truncate",
    },
}


@dag(
    dag_id=get_current_folder_name(),  # snowflake_dev_account_objects
    schedule=None,
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Createds objects in SF dev account and loads fake data",
    doc_md=__doc__,
    tags=["snowflake"],
)
def main():

    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    @task
    def process_params(**kwargs):
        """
        Processes the parameters passed to the DAG
        """
        params = kwargs.get("params", {})
        rows_to_insert = params.get("rows_to_insert", 1000)
        insert_method = params.get("insert_method", "truncate")

        if not any([params.get(key) for key in params.keys()]):
            raise ValueError("No databases, schemas, or tables provided")

        base_fields = {
            "rows_to_insert": rows_to_insert,
            "insert_method": insert_method,
        }

        if params.get("database"):
            #  if we have a database, get all the schemas in the DB and return them to create mapped tasks for each
            db = params["database"]
            schema_query = f"""
                SELECT catalog_name || '.' || schema_name AS schema_name
                FROM {db}.information_schema.schemata
                ORDER BY schema_name;
            """
            db_schemas = sf_prod_conn.execute_query(
                query=schema_query,
                role=source_role,
                warehouse=source_warehouse,
                returns_results=True,
            )
            return [
                {
                    "object_name": schema["SCHEMA_NAME"],
                    "object_type": "SCHEMA",
                    **base_fields
                }
                for schema in db_schemas
            ]

        if params.get("schemas"):
            return [
                {
                    "object_name": schema,
                    "object_type": "SCHEMA",
                    **base_fields
                }
                for schema in params["schemas"]
            ]

        if params.get("tables"):
            return [
                {
                    "object_name": table,
                    "object_type": "TABLE",
                    **base_fields
                }
                for table in params["tables"]
            ]

    @task(map_index_template="{{ object_name }}")
    def create_db_objects(config):
        """
        Creates objects in SF dev account
        """
        context = get_current_context()
        object_name = config["object_name"]
        context["object_name"] = object_name
        object_type = config["object_type"]
        insert_method = config["insert_method"]

        SnowflakeObjectSyncOperator(
            task_id="sync_snowflake_objects",
            object_type=object_type,
            object_name=object_name,
            insert_method=insert_method,
            source_role=source_role,
            target_role=target_role,
            source_warehouse=source_warehouse,
            target_warehouse=target_warehouse,
        ).execute()

    @task(map_index_template="{{ object_name }}")
    def load_fake_data(config):
        """
        Loads fake data into the created objects
        """
        context = get_current_context()
        object_name = config["object_name"]
        context["object_name"] = object_name
        object_type = config["object_type"]
        rows_to_insert = config["rows_to_insert"]

        SnowflakeFakerOperator(
            task_id="load_fake_data",
            object_type=object_type,
            object_name=object_name,
            rows_to_insert=rows_to_insert,
            role=target_role,
            warehouse=target_warehouse,
        ).execute()

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    start = start_task()
    params = process_params()
    ops = create_db_objects.expand(config=params)
    load_data = load_fake_data.expand(config=params)
    end = end_task()

    start >> params >> ops >> load_data >> end


main()
