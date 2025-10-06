import json
import logging
from datetime import datetime, timezone
from airflow.models import TaskInstance, XCom

from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.operators.dbt import DbtCoreOperator

from maintenance.airflow.airflow_logs.utils import (
    get_task_instances_from_airflow,
    get_xcoms_from_airflow,
    get_xcom_value,
    load_logs_to_snowflake,
    get_max_record_date_from_snowflake,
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
    def load_snowflake() -> str:

        last_loaded_record_date = get_max_record_date_from_snowflake(
            offset=1
        )

        last_loaded_record_date = (
            datetime.strptime(last_loaded_record_date, "%Y-%m-%dT%H:%M:%SZ")
            .replace(tzinfo=timezone.utc)
        )

        logging.info("Last loaded record date: {}".format(last_loaded_record_date))

        task_instances: list[TaskInstance] = get_task_instances_from_airflow(
            date_from=last_loaded_record_date
        )

        logging.info("Processing {} task instances".format(len(task_instances)))

        xcoms: list[XCom] = get_xcoms_from_airflow(
            date_from=last_loaded_record_date,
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

        records_str = json.dumps(records, default=str)

        load_logs_to_snowflake(
            records=records_str
        )

    dbt_objs = DbtCoreOperator(
        task_id="dbt_objs",
        dbt_command=f"dbt --use-experimental-parser build -s tag:airflow {DBT_CONFIG}",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback
    )

    load_snowflake() >> dbt_objs


dag = airflow_logs()
