from airflow.decorators import dag, task
from airflow.utils.dag_parsing_context import get_parsing_context
from datetime import timedelta, datetime
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest, dbt_post_execution_callback
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import DatasetEnum
from deel_custom_packages.operators.fivetran import CustomFivetranOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
import logging
import os
import yaml


DAG_PREFIX = "dbt"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, "r") as file:
    dbt_configs = yaml.safe_load(file)

for dbt_run in dbt_configs:
    name = dbt_run["name"]
    dag_id = f"{DAG_PREFIX}_{name}"
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue
    # create required args
    owner = dbt_run["owner"]
    schedule_interval = dbt_run["schedule_interval"]
    dbt_models_tags = dbt_run["dbt_models_tags"]
    description = dbt_run["description"]

    # create optional args
    sla_time_minutes = dbt_run.get("sla_time_minutes")
    connector_id = dbt_run.get("connector_id", "__dummy__")
    custom_dbt_command = dbt_run.get("custom_dbt_command")
    start_date = dbt_run.get("start_date", "2024-01-01")
    fivetran_timeout = dbt_run.get("fivetran_timeout", 60)
    fivetran_deferrable = dbt_run.get("fivetran_deferrable", False)
    datasets = dbt_run.get("dataset")

    sla_time_minutes = timedelta(minutes=sla_time_minutes) if sla_time_minutes else None

    if custom_dbt_command:
        dbt_command = custom_dbt_command
    else:
        dbt_command = f"dbt --use-experimental-parser build -s tag:{dbt_models_tags} {DBT_CONFIG}"

    default_args = {
        "owner": owner,
        "depends_on_past": False,
        "start_date": datetime.strptime(start_date, "%Y-%m-%d"),
        "on_failure_callback": slack.send_dag_failure_alert,
        "retry_delay": timedelta(minutes=1),
        "sla": sla_time_minutes,
    }

    @dag(
        dag_id=dag_id,
        schedule_interval=schedule_interval,
        max_active_runs=1,
        catchup=False,
        tags=["dbt", "dynamic", "dynamic_dbt_dag"],
        default_args=default_args,
        description=description,
        sla_miss_callback=slack.send_miss_sla if sla_time_minutes else None,
    )
    def run_dbt_models_dag():
        @task
        def start_task():
            """
            Dummy task to mark the beginning of the dag
            """
            logging.info("starting DAG run...")

        @task
        def download_manifest():
            """
            Download manifest
            """
            download_latest_manifest()

        @task.branch(task_id="check_fivetran_connector")
        def check_fivetran_connector(connector_id: str = None):
            logging.info(f"the connector ID is: {connector_id}")
            if connector_id != "__dummy__":
                return "fivetran_refresh"
            else:
                connector_id = "standstill_excepting"  # fivetran connector. This will not be refreshed.
                return "skip_fivetran_refresh"

        @task
        def skip_fivetran_refresh():
            """
            Dummy task to  skip fivetran refresh
            """
            logging.info("skipping fivetran refresh, no connector given")

        t_fivetran_refresh = CustomFivetranOperator(
            task_id="fivetran_refresh",
            fivetran_conn_id="fivetran_conn",
            connector_id=connector_id,
            on_failure_callback=slack.send_task_failure_alert,
            deferrable=fivetran_deferrable,
            execution_timeout=timedelta(minutes=fivetran_timeout),
        )

        t_run_dbt_models = DbtCoreOperator(
            task_id="run_dbt_models",
            dbt_command=dbt_command,
            on_failure_callback=dbt_post_execution_callback,
            on_success_callback=dbt_post_execution_callback,
            trigger_rule="one_success",
            outlets=None if not datasets else [
                DatasetEnum[dataset].value for dataset in datasets
            ],  # pushes dataset event to trigger other dags. Throws error if dataset is not found in DatasetEnum.
        )

        @task
        def end_task():
            """
            Dummy task to mark the end of the dag
            """
            logging.info("DAG run successfully.")

        t_start_task = start_task()
        t_download_manifest = download_manifest()
        t_check_fivetran_connector = check_fivetran_connector(connector_id=connector_id)
        t_skip_fivetran_refresh = skip_fivetran_refresh()
        t_end_task = end_task()

        (
            t_start_task
            >> t_download_manifest
            >> t_check_fivetran_connector
            >> [t_fivetran_refresh, t_skip_fivetran_refresh]
            >> t_run_dbt_models
            >> t_end_task
        )

    run_dbt_models_dag()
