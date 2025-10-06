import re
import logging
import cron_descriptor as cd
import snowflake.connector as sc

from datetime import datetime

from airflow import DAG
from airflow.models.taskinstance import TaskInstance

from sqlalchemy.exc import NoResultFound
from croniter import croniter
from deel_custom_packages.hooks.airflow_hook import AirflowHook

from deel_custom_packages.utils.snowflake_utils import snowflake_connection

logger = logging.getLogger("airflow.tasks")

NON_CRON_EXPRESSIONS_MAP = {
    "@yearly": "0 0 1 1 *",
    "@monthly": "0 0 1 * *",
    "@weekly": "0 0 * * 0",
    "@daily": "0 0 * * *",
    "@midnight": "0 0 * * *",
    "@hourly": "0 * * * *",
}


class AirflowDagInfoUtils():

    @staticmethod
    def extract_dbt_commands(command_line: str):
        """
            Get dbt commands from Airflow DAGs source code.

            Args:
            command_line (str): The command line to extract the dbt command.

            return:
                list: A list of strings containing dbt commands within DAG's source code
        """
        logger.info("Extracting dbt commands information.")

        dbt_commands = re.findall(
            pattern=r'(dbt(?:\s*[-a-zA-Z0-9:_]+\n*)+)',
            string=command_line
        )

        return [dbt_command for dbt_command in dbt_commands if "-s" in dbt_command]

    @staticmethod
    def extract_dbt_tags(command_line: str):
        """
            Get dbt tags from a given dbt command

            Args:
            command_line (str):  The command line to extract the dbt tags..

            return:
                list: A list of strings containing dbt commands within DAG's source code
        """
        logger.info("Extracting dbt tags information.")

        if not command_line:
            return None

        return re.findall(pattern=r'tag:([a-zA-Z0-9_]+)', string=command_line)

    @staticmethod
    def extract_fivetran_connectors(dag_source_code: str) -> list:
        """
            Extract Fivetran connector names from an Airflow DAG source code.

            Args:
                dag_source_code (str): The Airflow DAG source code.

            Returns:
                list: A list containing the found Fivetran connectors.
        """
        logger.info("Extracting Fivetran connectors information.")
        return list(set(re.findall(r"connector_id=\"([a-z_a-z]+)\"", dag_source_code)))

    @staticmethod
    def get_dbt_command_and_tags(dag: DAG) -> tuple[list, list]:
        """
            Returns Airflow dags' dbt commands as well as the
            dbt tags associated to the DAG execution.

            Args:
                dag (DAG): An instance of the target dag to get information about.

            Returns:
                tuple[list, list]: Two parameters containing dbt commands associated
                    to the DAG as well as the dbt tags associated with them.
        """

        dbt_commands = []
        dbt_tags = []

        for dag_task in dag.tasks:

            if dag_task.operator_name not in ("CustomBashOperator", "BashOperator", "DbtCoreOperator"):
                continue

            try:
                task_instance = TaskInstance(dag_task, execution_date=dag.latest_execution_date)
            except NoResultFound:
                logger.warning(f"No task instance found for {dag_task.task_id}")
                continue

            if task_instance.run_id:
                task_context = task_instance.get_template_context()

                dag_task.render_template_fields(task_context)

                if dag_task.operator_name == 'DbtCoreOperator':
                    task_command = getattr(dag_task, "dbt_command", None)

                    # If the dbt_command is not set, continue (e.g.: dynamic DAGs where the dbt command is not set)
                    if not task_command:
                        continue
                else:
                    task_command = getattr(dag_task, "bash_command", None)

                try:
                    dbt_command = AirflowDagInfoUtils.extract_dbt_commands(task_command)
                    dbt_tag = AirflowDagInfoUtils.extract_dbt_tags(task_command)
                except Exception as e:
                    logger.error(f"Error extracting dbt commands or tags from task {dag_task.task_id}: {e}")
                    raise e

                if len(dbt_command) > 0:
                    dbt_commands.extend(dbt_command)

                if len(dbt_tag) > 0:
                    dbt_tags.extend(dbt_tag)

        return dbt_commands, dbt_tags

    @staticmethod
    def get_fivetran_tasks(dag: DAG) -> list:
        """
            Parses the DAG's code and searchs for dbt commands, dbt tags and fivetran triggers.

            Args:
                dag (DAG): An instance of the target dag to get information about.

            Returns:
                list: A list containing found fivetran connectors.
        """

        logger.info(f"Searching dbt and Fivetran tasks for {dag.dag_id}")

        with open(dag.full_filepath, 'r') as dag_file:
            dag_code = dag_file.read()

            fivetran_connectors = AirflowDagInfoUtils.extract_fivetran_connectors(
                dag_source_code=dag_code
            )

            return fivetran_connectors

    @staticmethod
    def get_create_table_command(
        database_name: str,
        schema_name: str,
        table_name: str
    ) -> tuple[list, str]:
        """
            Get Snowflake create table command and table columns.

            Args:
                database_name (str): Snowflake target database.
                schema_name (str): Snowflake target schema.
                table_name (str): Snowflake target table.

            Returns:
                tuple[list, str]: A tuple of yeilds containig Snowflake table's
                    columns as well as the create table command to generate the
                    table.
        """

        logger.info(f"Building Snowflake create table command for {database_name}.{schema_name}.{table_name}.")

        snowflake_columns = [
            ("dag_id", "VARCHAR"),
            ("description", "VARCHAR"),
            ("schedule_interval", "VARCHAR"),
            ("schedule_description", "VARCHAR"),
            ("is_paused", "VARCHAR"),
            ("owner", "VARCHAR"),
            ("tags", "VARCHAR"),
            ("dbt_commands", "VARCHAR"),
            ("dbt_tags", "VARCHAR"),
            ("fivetran_connectors", "VARCHAR"),
            ("created_at", "TIMESTAMP")
        ]

        snowflake_ddl = f"CREATE OR REPLACE TABLE {database_name}.{schema_name}.{table_name} ("

        snowflake_ddl = snowflake_ddl + ",".join([f"{column[0]} {column[1]}" for column in snowflake_columns])

        snowflake_ddl = snowflake_ddl + ");"

        snowflake_column_names = [column[0] for column in snowflake_columns]

        return snowflake_column_names, snowflake_ddl

    @staticmethod
    def get_dag_schedule_description(dag_schedule) -> str:
        """
            A function that parses a cron expression to a human readable description
            this info is acquired based on the cron_descriptor library.

            Args:
                dag_schedule (any): An object containing the dag schedule attribute instance.

            Returns:
                str: A string value containing the description of the cron expression meaning.
        """

        if not isinstance(dag_schedule, str) and not dag_schedule:
            return "Manual"
        elif not isinstance(dag_schedule, str):
            return None
        elif not croniter.is_valid(dag_schedule):
            return "Invalid"

        if dag_schedule.startswith("@"):
            return cd.get_description(
                expression=NON_CRON_EXPRESSIONS_MAP.get(dag_schedule, None)
            )
        else:
            return cd.get_description(
                expression=dag_schedule
            )

    @staticmethod
    def store_airflow_dags_info(target_database: str, target_schema: str, target_table: str) -> int:
        """
            Persists Airflow DAGs information to Snowflake.

            Args:
                target_database (str): Snowflake target database.
                target_schema (str): Snowflake target schema.
                target_table (str): Snowflake target table.

            Returns:
                int: Amount of records inserted to Snowflake.
        """

        records: list = []

        airflow_hook = AirflowHook()

        airflow_dags: dict[str, DAG] = airflow_hook.get_airflow_dags(
            read_dags_from_db=True
        )

        for airflow_dag in airflow_dags.values():
            logger.info(f"Collection data from Airflow DAG {airflow_dag.dag_id}")

            airflow_dag_schedule_description = (
                AirflowDagInfoUtils.get_dag_schedule_description(
                    dag_schedule=airflow_dag.schedule_interval
                )
            )

            dbt_commands, dbt_tags = (
                AirflowDagInfoUtils.get_dbt_command_and_tags(
                    dag=airflow_dag
                )
            )

            fivetran_connectors = (
                AirflowDagInfoUtils.get_fivetran_tasks(
                    dag=airflow_dag
                )
            )

            records.append(
                [
                    str(airflow_dag.dag_id),
                    str(airflow_dag.description),
                    str(airflow_dag.schedule_interval),
                    airflow_dag_schedule_description,
                    str(airflow_dag.is_paused),
                    str(airflow_dag.owner),
                    str(airflow_dag.tags) if airflow_dag.tags else None,
                    str(dbt_commands) if dbt_commands else None,
                    str(dbt_tags) if dbt_tags else None,
                    str(fivetran_connectors) if fivetran_connectors else None,
                    datetime.now().strftime("%Y-%m-%d %H:%m:%S.%f")
                ]
            )

        snowflake_columns, snowflake_ddl = (
            AirflowDagInfoUtils.get_create_table_command(
                database_name=target_database,
                schema_name=target_schema,
                table_name=target_table
            )
        )

        snowflake_query_placeholders = ",".join("?" * len(snowflake_columns))

        snowflake_insert_statement = (
            f"""
                insert into {target_database}.{target_schema}.{target_table}({','.join(snowflake_columns)})
                     values({snowflake_query_placeholders});
            """
        )

        logger.info(f"Inserting data to Snowflake using the following statement: {snowflake_insert_statement}")

        sc.paramstyle = "qmark"

        with snowflake_connection() as snowflake_conn:
            snowflake_cursor = snowflake_conn.cursor()

            logger.info(f"Creating Snowflake schema {target_database}.{target_schema} if it not exists")
            snowflake_cursor.execute(f"CREATE SCHEMA IF NOT EXISTS {target_database}.{target_schema};")

            logger.info(f"Recreating the Snowflake table {target_database}.{target_schema}.{target_table}")
            snowflake_cursor.execute(snowflake_ddl)

            logging.info(f"Persisting {len(records)} records to Snowflake.")
            snowflake_cursor.executemany(snowflake_insert_statement, records)

            if not snowflake_cursor.is_closed():
                snowflake_cursor.close()

        return len(records)
