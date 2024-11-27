from datetime import datetime, timedelta
from airflow.decorators import dag, task, task_group
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from looker_api.looker_data_dictionary.utils.looker_dictionary_utils import execute
from looker_api.looker_data_dictionary.utils.views_sql_table_utils import (
    get_looker_file_paths,
    parse_lokml_views,
    insert_snowflake,
)
from looker_api.looker_data_dictionary.utils.looker_data_getter import (
    LookerDataGetter,
    CONFIGS,
    get_dashboards,
    get_dashboard_elements,
)

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2024, 2, 28),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}


@dag(
    schedule="45 2 * * *",
    dag_id=get_current_folder_name(),  # looker_data_dictionary
    max_active_runs=1,
    catchup=False,
    tags=["looker", "api", "data dictionary"],
    default_args=default_args,
    description="Gets All Looker Models and explores to build Looker's data dictionary.",
)
def looker_data_dictionary():

    @task
    def run_etl(**context):
        execute()

    @task
    def get_data_from_config(config: dict):
        """
        Gets data for the looker endpoints, using the LookerDataGetter().
        All data from defined in the CONFIG
        """
        LookerDataGetter(**config).execute_etl()

    @task
    def load_dashboards():
        return get_dashboards()

    @task
    def load_dashboard_elements(ids):
        get_dashboard_elements(ids, batch_size=25, threads=8, timeout=2000)

    @task_group(group_id="view_sql_table_tasks")
    def views_sql_table():
        # @task
        # def get_file_paths():
        #     return

        @task
        def parse_views():
            file_paths = get_looker_file_paths()
            return parse_lokml_views(file_paths)

        @task
        def load_snowflake(data):
            insert_snowflake(data)

        load_snowflake(parse_views())

    all_other_data = get_data_from_config.expand(config=CONFIGS)
    [
        run_etl(),
        all_other_data,
        load_dashboard_elements(load_dashboards()),
        views_sql_table(),
    ]


looker_data_dictionary()
