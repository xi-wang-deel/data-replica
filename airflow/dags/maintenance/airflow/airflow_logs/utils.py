import os
import json

from datetime import datetime

from airflow.models import TaskInstance, XCom
from airflow.utils.db import create_session

from deel_custom_packages.utils.snowflake_utils import snowflake_connection


def get_airflow_tasks_create_table_statement(table_name: str) -> str:

    return f"""
        CREATE OR REPLACE TABLE {table_name} (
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
            .filter(TaskInstance.execution_date > date_from)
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
            .filter(XCom.execution_date > date_from, XCom.key == expected_xcom_key)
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


def load_logs_to_snowflake(records: str) -> str:

    database_name = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    target_table = f"{database_name}.AIRFLOW.TASKS"

    create_table_statement = get_airflow_tasks_create_table_statement(
        table_name=target_table
    )

    records: list[dict] = json.loads(records)
    rows = [tuple(r.values()) for r in records]

    columns = ",".join(records[0].keys())
    values = ",".join(["%s"] * len(records[0]))
    query = f"insert into {target_table}({columns}) values ({values})"

    with snowflake_connection() as con:
        con.cursor().execute(create_table_statement)

        for i in range(0, len(rows), 16300):
            con.cursor().executemany(query, rows[i : i + 16300])

    return "Loaded {} records into {}".format(len(records), target_table)
