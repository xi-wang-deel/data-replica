import re
import logging
import datetime
import snowflake.connector as sc
from airflow.models import DagBag, Variable
from cron_descriptor import get_description
from airflow import DAG
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.slack_utils import slack

"""
This DAG is collects relevant data for all airflow dags, such as schedule, has dbt commands, fivetran syncs etc.
The data is stored on snowflake in raw.data_observability.airflow_dags
"""

NON_CRON_EXPRESSIONS_MAP = {
    "@yearly": "0 0 1 1 *",
    "@monthly": "0 0 1 * *",
    "@weekly": "0 0 * * 0",
    "@daily": "0 0 * * *",
    "@midnight": "0 0 * * *",
    "@hourly": "0 * * * *",
}


def get_dbt_and_fivetran_tasks(file_path):
    """Parses the dag's code and finds dbt commands and fivetran triggers"""
    with open(file_path, "r") as f:
        code = f.read()
        dbt_commands_raw = re.findall(r"(dbt(?:\s*[-a-zA-Z0-9:_]+\n*)+)", code)
        dbt_commands_final = [dbt for dbt in dbt_commands_raw if "-" in dbt]
        fivetran_connector = list(
            set(re.findall(r"connector_id=\"([a-z_a-z]+)\"", code))
        )
    return dbt_commands_final, fivetran_connector


def list_dags():
    RAW_DB = "DEV_RAW" if Variable.get("is_prod") == "false" else "RAW"
    TABLE_NAME = f"{RAW_DB}.data_observability.airflow_dags"
    CREATE_TABLE = f"""
    CREATE TABLE IF NOT EXISTS {TABLE_NAME} (
                                dag_id varchar,
                                description varchar,
                                schedule_interval varchar,
                                schedule_description varchar,
                                is_paused BOOLEAN,
                                owner varchar,
                                tags varchar,
                                dbt_commands varchar,
                                fivetran_connectors varchar
    )
    """
    dag_bag = DagBag(include_examples=False)
    data = []
    logging.info(TABLE_NAME)
    logging.info(Variable.get("is_prod"))
    for dag in dag_bag.dags.values():
        logging.info(f"Collecting data for {dag.dag_id}...")
        schedule_description = ""

        if isinstance(
            dag.schedule_interval, str
        ):  # is a cron expression or @daily, @weekly etc..
            if dag.schedule_interval.startswith("@"):
                schedule_description = get_description(
                    NON_CRON_EXPRESSIONS_MAP.get(dag.schedule_interval, None)
                )
            else:
                schedule_description = get_description(dag.schedule_interval)
        elif not dag.schedule_interval:
            schedule_description = "Manual"
        else:
            schedule_description = None
        dbt_commands, fivetran_connectors = get_dbt_and_fivetran_tasks(
            dag.full_filepath
        )

        data.append(
            [
                str(dag.dag_id),
                str(dag.description),
                str(dag.schedule_interval),
                schedule_description,
                str(dag.is_paused),
                str(dag.owner),
                str(dag.tags) if dag.tags else None,
                str(dbt_commands) if dbt_commands else None,
                str(fivetran_connectors) if fivetran_connectors else None,
            ]
        )
    for row in data:
        logging.info(f"Length: {str(len(row))}")
    cols = [
        "dag_id",
        "description",
        "schedule_interval",
        "schedule_description",
        "is_paused",
        "owner",
        "tags",
        "dbt_commands",
        "fivetran_connectors",
    ]
    placeholders = ",".join("?" * len(cols))
    sql = f"insert into {TABLE_NAME}({','.join(cols)}) values({placeholders})"
    logging.info(f"SQL: {sql}")
    sc.paramstyle = "qmark"
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(f"CREATE SCHEMA IF NOT EXISTS {RAW_DB}.data_observability;")
        cursor.execute(CREATE_TABLE)
        cursor.execute(f"TRUNCATE TABLE {TABLE_NAME};")
        cursor.executemany(sql, data)


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2023, 8, 1),
    "email": ["leonardo.henriques@deel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # airflow_dags_info
    schedule_interval="0 4 * * *",
    tags=["maintenance", "data observability"],
    default_args=default_args,
    description="Collects data relevant to DAGs and makes it available on snowflake",
    catchup=False,
)

dag_info = PythonOperator(task_id="list_dags", dag=dag, python_callable=list_dags)
dag_info
