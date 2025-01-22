from airflow.decorators import dag, task, task_group
from airflow.models import Variable
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from maintenance.snowflake_sandbox_environments.utils import (
    get_individual_dev_environment_prefixes,
    generate_dev_environment,
)
import datetime
import logging


log = logging.getLogger("airflow.task")
sand_dbs = [
    "TRANSFORMATION",
    "ANALYTICS",
    "OUTBOUND_INTEGRATIONS",
    "PEOPLE_ANALYTICS",
    "DATA_SCIENCE",
]
dev_dbs = sand_dbs + ["RAW", "CUSTOMER_ANALYTICS_REPORTING"]


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "on_failure_callback": slack.send_dag_failure_alert,
    "start_date": datetime.datetime(2023, 2, 22),
    "params": {
        "prefixes": [],
        "databases": sand_dbs,
    },
}


@dag(
    dag_id=get_current_folder_name(),  # snowflake_sandbox_environments
    schedule_interval="30 0 * * 1-5",
    description="Generates individual dev environments for users with a row in raw.data_team.individual_environments",
    catchup=False,
    tags=["dev", "daily"],
    default_args=default_args,
    render_template_as_native_obj=True,
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting DAG run...")

    @task
    def set_configs(**context):
        get_individual_dev_environment_prefixes(db_list=sand_dbs, **context)
        var_default = {"prefixes": [], "databases": [], "manual_config": False}
        configs = Variable.get("sandbox_env_config", var_default, deserialize_json=True)
        return configs

    @task(retries=2, retry_delay=datetime.timedelta(minutes=5))
    def create_dev_dbs(prefix, db, manual_config):
        generate_dev_environment(prefix, db, manual_config)

    @task
    def process_xcoms(xcom_dict, xcom_value):
        return xcom_dict[xcom_value]

    @task_group
    def process_configs(configs):
        return {
            "prefixes": process_xcoms.override(task_id="prefixes")(configs, "prefixes"),
            "databases": process_xcoms.override(task_id="dbs")(configs, "databases"),
            "manual_config": process_xcoms.override(task_id="manual_config")(
                configs, "manual_config"
            ),
        }

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    t_start_task = start_task()
    t_set_configs = set_configs()
    g_process_configs = process_configs(t_set_configs)
    t_generate_dev_dbs = (
        create_dev_dbs.override(task_id="generate_dev_dbs")
        .partial(manual_config=g_process_configs["manual_config"])
        .expand(
            prefix=["dev"],
            db=dev_dbs,
        )
    )
    t_generate_sand_dbs = (
        create_dev_dbs.override(task_id="generate_sand_dbs")
        .partial(manual_config=g_process_configs["manual_config"])
        .expand(
            prefix=g_process_configs["prefixes"],
            db=g_process_configs["databases"],
        )
    )
    t_end_task = end_task()

    t_start_task >> t_set_configs
    t_generate_dev_dbs >> t_generate_sand_dbs >> t_end_task


main()
