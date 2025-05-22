import os
import json
import logging

from datetime import datetime

from airflow.models import TaskInstance, XCom
from airflow.utils.db import create_session

from deel_custom_packages.utils.snowflake_utils import snowflake_connection


def get_airflow_tasks_create_table_statement(table_name: str, is_temporary: bool = False) -> str:

    create_table_statement = "CREATE OR REPLACE TEMPORARY TABLE" if is_temporary else "CREATE TABLE IF NOT EXISTS"

    return f"""
        {create_table_statement} {table_name} (
            TASK_ID VARCHAR,
            DAG_ID VARCHAR,
            DBT_INVOCATION_ID VARCHAR,
            STATE VARCHAR,
            RUN_TYPE VARCHAR,
            EXECUTION_DATE TIMESTAMP_TZ,
            START_DATE TIMESTAMP_TZ,
            END_DATE TIMESTAMP_TZ,
            RUN_ID VARCHAR,
            MAP_INDEX NUMBER,
            TASK_START_DATE TIMESTAMP_NTZ,
            TASK_END_DATE TIMESTAMP_NTZ,
            DURATION FLOAT,
            TRY_NUMBER NUMBER,
            MAX_TRIES NUMBER,
            OPERATOR VARCHAR
        );
    """


def get_task_instances_from_airflow(date_from: datetime) -> list[TaskInstance]:
    """
        A function that returns Airflow task
        instances based on a reference date.

        Args:
            date_from (datetime): A reference data to query TaskIntance data from.

        Returns:
            list[TaskInstance]: Returns a list of Airflow task instance
    """

    with create_session() as airflow_db_session:
        task_instance_query = (
            airflow_db_session
            .query(TaskInstance)
            .filter(TaskInstance.execution_date >= date_from, TaskInstance.start_date is not None)
        )

        return task_instance_query.all()


def get_xcoms_from_airflow(date_from: datetime, expected_xcom_key: str) -> list[XCom]:
    """
        A function that returns Airflow XComs
        based on the reference date.

        Args:
            date_from (datetime): A reference data to query XComs data from.

        Returns:
            list[XCom]: Returns a list of Airflow Xcoms
    """

    with create_session() as airflow_db_session:
        xcom_query = (
            airflow_db_session
            .query(XCom)
            .filter(XCom.execution_date >= date_from, XCom.key == expected_xcom_key)
        )

        return xcom_query.all()


def get_xcom_value(
    xcoms: list[XCom],
    dag_id: str,
    task_id: str,
    execution_date: str,
    key: str
) -> any:
    """
        A function that returns the xcom value for a
        given list of Airflow xcoms.

        Args:
            xcoms (list[Xcom]): A list of Airflow Xcoms
            dag_id (str): The Airflow DAG id used to find from where the XCom should come from.
            task_id (str): The Airflow TASK id used to find from where the XCom should come from.
            task_id (str): The Airflow TASK execution date used to find from where the XCom should come from.
            key (str): The desired xcom key

        returns:
            (any): The value within the XCOM
    """

    task_xcoms = [
        xcom for xcom in xcoms
        if xcom.task_id == task_id and xcom.dag_id == dag_id and xcom.execution_date == execution_date
    ]

    target_xcom = [xcom for xcom in task_xcoms if xcom.key == key]

    if len(target_xcom):

        xcom_value = target_xcom[0].value

        if isinstance(xcom_value, list):
            return xcom_value[0]

        return xcom_value

    return None


def get_max_record_date_from_snowflake(offset: int = 0) -> str:
    """
        A function that returns the maximum record date from the Airflow
        tasks table in Snowflake based on the execution_date field from
        airflow.tasks table.

        Args:
            offset (int): The number of hours to offset the maximum record date.

        Returns:
            str: The maximum record date in the format YYYY-MM-DDTHH:MM:SSZ
    """

    database_name = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    target_table = f"{database_name}.AIRFLOW.TASKS"

    query_statement = f"""
        select to_varchar(
                    coalesce(
                        max(execution_date - interval '{offset} hour'),
                        '2022-01-01T00:00:00'::TIMESTAMP_NTZ
                    ),
                    'yyyy-mm-ddTHH:MI:ssZ'
                )
        from {target_table}
        where state not in ('success', 'removed', 'skipped', 'failed')
    """

    with snowflake_connection() as con:
        execution_cursor = con.cursor()

        execution_cursor.execute(query_statement)

        max_date = execution_cursor.fetchone()[0]

    return max_date


def load_logs_to_snowflake(records: str) -> str:
    """
        This function loads the Airflow tasks data into Snowflake.

        Args:
            records (str): The Airflow execution records to load to Snowflake.

        Returns:
            str: A message indicating the number of records loaded
    """

    database_name = os.getenv("SNOWFLAKE_RAW_DB", "RAW")

    target_temp_table = f"{database_name}.AIRFLOW.TEMP_TASKS"
    target_final_table = f"{database_name}.AIRFLOW.TASKS"

    create_final_table_statement = get_airflow_tasks_create_table_statement(
        table_name=target_final_table,
        is_temporary=False
    )

    create_temporary_table_statement = get_airflow_tasks_create_table_statement(
        table_name=target_temp_table,
        is_temporary=True
    )

    records: list[dict] = json.loads(records)

    rows = [tuple(r.values()) for r in records]
    columns = records[0].keys()

    insert_columns: str = ",".join(columns)
    insert_values: str = ",".join([f"source.{column}" for column in columns])

    update_values = ",".join([f"target.{column} = source.{column}" for column in columns])

    insert_values_query_params = ",".join(["%s"] * len(records[0]))

    merge_statement = f"""
        merge into {target_final_table} as target
        using {target_temp_table} as source
        on target.task_id = source.task_id
        and target.dag_id = source.dag_id
        and target.run_id = source.run_id
        and target.map_index = source.map_index
        and target.execution_date = source.execution_date
        and target.try_number = source.try_number
        when matched and (
            target.end_date >= source.end_date or
            (target.start_date is null and source.start_date is not null) or
            (target.start_date is null and source.start_date is null)
        ) then
            update set
                {update_values}
        when not matched then
            insert ({insert_columns})
            values ({insert_values});
    """

    with snowflake_connection() as con:
        execution_cursor = con.cursor()

        execution_cursor.execute(create_final_table_statement)
        execution_cursor.execute(create_temporary_table_statement)

        logging.info(f"Inserting airflow logs into temporary table {target_temp_table} before merging.")

        for round in range(0, len(rows), 16300):
            execution_cursor.executemany(
                f"insert into {target_temp_table}({insert_columns}) values ({insert_values_query_params})",
                rows[round : round + 16300]
            )

        logging.info(f"Merging Airflow logs into final table {target_final_table}.")

        execution_cursor.execute(merge_statement)

    return "Loaded {} records into {}".format(len(records), target_final_table)
