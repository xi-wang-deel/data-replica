import os
import json
import logging
from typing import Dict, List
from datetime import datetime, timezone
from airflow.models import TaskInstance, XCom

from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.operators.dbt import DbtCoreOperator

from maintenance.airflow.airflow_logs.utils import (
    get_task_instances_from_airflow,
    get_xcoms_from_airflow,
    get_xcom_value,
    get_airflow_tasks_create_table_statement
)

default_args = {
    "owner": get_owner("data_platform"),
    "start_date": datetime(2022, 4, 28),
    "on_failure_callback": slack.send_dag_failure_alert,
}


@dag(
    dag_id=get_current_folder_name(),  # airflow_logs
    schedule_interval="@hourly",
    default_args=default_args,
    catchup=False,
    description="Load airflow logs into snowflake",
    tags=["maintenance", "airflow"],
)
def airflow_logs():
    @task
    def get_min_date() -> Dict[str, str]:
        table = (
            os.getenv("SNOWFLAKE_TRANSFORMATION_DB")
            + ".stg_dbt_internal_metrics.airflow_logs"
        )

        con = snowflake_connection()
        qry = f"""
        select to_varchar(min(execution_date), 'yyyy-mm-ddThh:mm:ssZ')
        from {table}
        where state not in ('success', 'removed', 'skipped', 'failed')
        """
        try:
            min_date = con.cursor().execute(qry).fetchone()
        except Exception as e:
            logging.error(e)
            min_date = [None]
        finally:
            con.close()

        min_date = min_date[0] if min_date[0] else "2022-01-01T00:00:00Z"
        logging.info(f"Using min_date as {min_date}")

        return {"min_date": min_date}

    @task
    def get_logs(date: dict) -> str:
        min_date = datetime.strptime(
            date.get("min_date"), "%Y-%m-%dT%H:%M:%SZ"
        ).replace(tzinfo=timezone.utc)

        task_instances: list[TaskInstance] = get_task_instances_from_airflow(
            date_from=min_date
        )

        logging.info("Processing {} task instances".format(len(task_instances)))

        xcoms: list[XCom] = get_xcoms_from_airflow(
            date_from=min_date,
            expected_xcom_key="dbt_invocation_id"
        )

        logging.info("Processing {} xcoms".format(len(xcoms)))

        records = [
            {
                "task_id": task.task_id,
                "dag_id": task.dag_id,
                "dbt_invocation_id": get_xcom_value(
                    xcoms,
                    task.dag_id,
                    task.task_id,
                    task.execution_date,
                    "dbt_invocation_id"
                ),
                "state": task.state,
                "execution_date": task.dag_run.execution_date,
                "start_date": task.dag_run.start_date,
                "end_date": task.dag_run.end_date,
                "run_type": task.dag_run.run_type,
                "run_id": task.run_id,
                "map_index": task.map_index,
                "task_start_date": task.start_date,
                "task_end_date": task.end_date,
                "duration": task.duration,
                "try_number": task.try_number,
                "max_tries": task.max_tries,
                "operator": task.operator,
            }
            for task in task_instances
        ]

        return json.dumps(records, default=str)

    @task
    def load_snowflake(records: str) -> str:

        database_name = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
        target_table = f"{database_name}.AIRFLOW.TASKS"

        create_table_statement = get_airflow_tasks_create_table_statement(
            table_name=target_table
        )

        records: List[dict] = json.loads(records)
        rows = [tuple(r.values()) for r in records]

        columns = ",".join(records[0].keys())
        values = ",".join(["%s"] * len(records[0]))
        query = f"insert into {target_table}({columns}) values ({values})"

        with snowflake_connection() as con:
            con.cursor().execute(create_table_statement)

            for i in range(0, len(rows), 16300):
                con.cursor().executemany(query, rows[i : i + 16300])

        return "Loaded {} records into {}".format(len(records), target_table)

    dbt_objs = DbtCoreOperator(
        task_id="dbt_objs",
        dbt_command=f"dbt --use-experimental-parser build -s tag:airflow {DBT_CONFIG}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback
    )

    max_date = get_min_date()
    logs = get_logs(max_date)
    load_snowflake(logs) >> dbt_objs


dag = airflow_logs()
