from airflow.decorators import dag, task
from airflow.utils.dag_parsing_context import get_parsing_context
from datetime import timedelta, datetime
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, download_latest_manifest
from deel_custom_packages.utils.slack_utils import slack
from fivetran_provider_async.operators import FivetranOperator
import logging
import os
import subprocess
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
    if current_dag_id is not None and current_dag_id != dag_id:
        continue
    # create required args
    owner = dbt_run["owner"]
    schedule_interval = dbt_run["schedule_interval"]
    dbt_models_tags = dbt_run["dbt_models_tags"]
    description = dbt_run["description"]

    # create optional args
    sla_miss_callback = dbt_run.get("sla_miss_callback")
    sla_time_minutes = dbt_run.get("sla_time_minutes")
    connector_id = dbt_run.get("connector_id")
    custom_dbt_command = dbt_run.get("custom_dbt_command")
    start_date = dbt_run.get("start_date", "2024-01-01")

    sla_miss_callback = slack.send_miss_sla if sla_miss_callback else None
    sla_time_minutes = sla_time_minutes if sla_time_minutes else 60
    default_args = {
        "owner": owner,
        "depends_on_past": False,
        "start_date": datetime.strptime(start_date, "%Y-%m-%d"),
        "retries": 1,
        "on_failure_callback": slack.send_dag_failure_alert,
        "retry_delay": timedelta(minutes=1),
    }

    @dag(
        dag_id=dag_id,
        schedule_interval=schedule_interval,
        max_active_runs=1,
        catchup=False,
        tags=["dbt", "dynamic", "dynamic_dbt_dag"],
        default_args=default_args,
        description=description,
        sla_miss_callback=sla_miss_callback,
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
            if connector_id:
                return "fivetran_refresh"
            else:
                return "skip_fivetran_refresh"

        @task
        def skip_fivetran_refresh():
            """
            Dummy task to  skip fivetran refresh
            """
            logging.info("skipping fivetran refresh, no connecot given")

        t_fivetran_refresh = FivetranOperator(
            task_id="fivetran_refresh",
            fivetran_conn_id="fivetran_conn",
            connector_id=connector_id,
            on_failure_callback=slack.send_task_failure_alert,
            deferrable=False,
            execution_timeout=datetime.timedelta(minutes=60),
            sla=timedelta(minutes=sla_time_minutes),
        )

        @task(
            on_failure_callback=slack.send_dbt_failure_alert, trigger_rule="one_success"
        )
        def run_dbt_models(dbt_models_tags: str = None, custom_dbt_command: str = None):
            """
            Executed a dbt command
            """
            if custom_dbt_command:
                dbt_command = custom_dbt_command
            else:
                dbt_command = f"dbt --use-experimental-parser build -s tag:{dbt_models_tags} {DBT_CONFIG}"
            logging.info(f"running the dbt command: {dbt_command}")
            result = subprocess.run(
                dbt_command, shell=True, check=True, text=True, capture_output=True
            )
            return result.stdout.strip()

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
        t_run_dbt_models = run_dbt_models(dbt_models_tags, custom_dbt_command)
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
