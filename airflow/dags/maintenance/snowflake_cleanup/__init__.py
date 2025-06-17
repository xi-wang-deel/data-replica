"""
Snapshot of all Snowflake Objects Daily and cleanup/archive obsolete objects
"""

from datetime import timedelta

from airflow.decorators import dag, task, task_group
from airflow.utils.dates import days_ago
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from maintenance.snowflake_cleanup.snowflake_cleanup_utils import (
    parse_manifest,
    obsolete_objects_cleanup,
    find_broken_views_across_databases,
    find_empty_schemas_across_databases,
    drop_expired_tables,
    rename_empty_schemas,
    drop_expired_schemas,
)
from dag_owners.owners import get_owner
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod
from maintenance.snowflake_cleanup.snowflake_cleanup_config import (
    DB_LIST,
    OBSOLETE_DBT_MODEL_EXCEPTIONS,
    OBSOLETE_SNOWFLAKE_TABLES_EXCEPTIONS,
)
import logging


log = logging.getLogger("airflow.task")

DEV_PREFIX = "DEV_" if not is_prod() else ""

default_args = {
    "owner": get_owner("data_platform"),
    "start_date": days_ago(1),
    "tags": ["snowflake", "cleanup", "daily"],
    "retry_delay": timedelta(seconds=60),
    "depends_on_past": False,
    "catchup": False,
    "execution_timeout": timedelta(minutes=120),
    "on_failure_callback": slack.send_dag_failure_alert,
    "doc_md": "README.md",
    "params": {
        "cleanup_dbs": [f"'{DEV_PREFIX}{db}'" for db in DB_LIST],
        "backup_tables_ttl": 30,
        "make_permanent_backup": False,
        "max_objects_removal": 20,
    },
}


@dag(
    dag_id=get_current_folder_name(),  # snowflake_cleanup
    schedule_interval="0 2 * * *" if is_prod() else None,
    user_defined_macros={
        "is_prod": is_prod,
    },
    description="Job for Snowflake Obsolete Objects Cleanup/Backup",
    catchup=False,
    max_active_runs=1,
    concurrency=1,
    tags=["snowflake", "cleanup", "daily"],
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
        group_id="load_snapshots",
        tooltip="This task group is responsible for loading snapshots of snowflake objects",
    )
    def load_snapshots():
        load_databases = SnowflakeOperator(
            task_id="load_databases",
            sql="sql/load_databases_snapshots.sql",
            snowflake_conn_id="snowflake_load_conn",
        )
        load_schemas = SnowflakeOperator(
            task_id="load_schemas",
            sql="sql/load_schemas_snapshots.sql",
            snowflake_conn_id="snowflake_load_conn",
        )

        load_tables = SnowflakeOperator(
            task_id="load_tables",
            sql="sql/load_tables_snapshots.sql",
            snowflake_conn_id="snowflake_load_conn",
        )

        load_databases >> [load_schemas, load_tables]

    @task_group(
        group_id="manifest_processing",
        tooltip="This task group is responsible for parsing and loading manifest into raw.manifest",
    )
    def manifest_processing():

        create_manifest_schema = SnowflakeOperator(
            task_id="create_manifest_schema",
            sql="ddl/create_manifest_schema.sql",
            snowflake_conn_id="snowflake_load_conn",
        )

        load_manifest_tables = SnowflakeOperator(
            task_id="load_manifest_tables",
            sql="sql/load_manifest_tables.sql",
            snowflake_conn_id="snowflake_load_conn",
        )

        @task
        def load_manifest():
            """
            Task to parse manifest
            """
            parse_manifest()
            log.info("load_manifest run successfully.")

        dbt_build = DbtCoreOperator(
            task_id="dbt_build",
            dbt_command=f"dbt --use-experimental-parser build -s tag:dbt_manifest {DBT_CONFIG}",
        )

        create_manifest_schema >> load_manifest() >> load_manifest_tables >> dbt_build

    @task_group(
        group_id="objects_cleanup",
        tooltip="This task group is responsible for backing up and dropping obsolete objects",
    )
    def objects_cleanup():

        @task
        def backup_drop_obsolete_objects(params=None, **context):
            """
            drop obsolete objects after backup
            """
            obsolete_objects = obsolete_objects_cleanup(
                ",".join(params["cleanup_dbs"]),
                OBSOLETE_DBT_MODEL_EXCEPTIONS,
                OBSOLETE_SNOWFLAKE_TABLES_EXCEPTIONS,
                context,
                params["backup_tables_ttl"],
                params["make_permanent_backup"],
                params["max_objects_removal"],
            )
            log.info(obsolete_objects)
            log.info("backup_drop_obsolete_objects run successfully.")

        @task
        def drop_broken_views(params=None):
            """
            drop broken views
            """
            broken_views = find_broken_views_across_databases(
                "monitoring",
                "monitoring",
                [db.replace("'", "") for db in params["cleanup_dbs"]],
            )
            log.info(broken_views)
            log.info("drop_broken_views run successfully.")

        @task
        def drop_empty_schemas(params=None):
            """
            drop empty schemas
            """
            role = "TRANSFORMER"
            warehouse = "TRANSFORMING"

            if not is_prod():
                role = "DEVELOPER"
                warehouse = "DEV"

            empty_schemas = find_empty_schemas_across_databases(
                role,
                warehouse,
                [db.replace("'", "") for db in params["cleanup_dbs"]],
            )

            if empty_schemas:
                log.info("Empty schemas found! Renaming them...")
                rename_empty_schemas(
                    role,
                    warehouse,
                    empty_schemas,
                )

            drop_expired_schemas(
                role,
                warehouse,
                [db.replace("'", "") for db in params["cleanup_dbs"]],
            )

            log.info(empty_schemas)
            log.info("drop_empty_schemas run successfully.")

        @task
        def drop_expired_archive_tables():
            """
            Task to drop archived/backedup tables that have expired
            """
            drop_expired_tables("monitoring", "monitoring", "snowflake_archive")
            log.info("Task run successfully.")

        (
            backup_drop_obsolete_objects()
            >> drop_broken_views()
            >> drop_empty_schemas()
            >> drop_expired_archive_tables()
        )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    start_task() >> create_schema
    (
        create_schema
        >> load_snapshots()
        >> manifest_processing()
        >> objects_cleanup()
        >> end_task()
    )


main()
