from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from datetime import datetime
from deel_custom_packages.operators.anonymization.anonymization import (
    AnonymizationOperator,
    AnonymizationTablesOperator,
)
from deel_custom_packages.utils.os_utils import get_current_folder_name
import logging


log = logging.getLogger("airflow.task")

CONNECTOR_ID = "palm_continually"
default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),  # test_anonymization
    schedule="0 */6 * * *",
    start_date=datetime(2024, 8, 26),
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    tags=["tests", "anonymization"],
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    get_anon_tables = AnonymizationTablesOperator(
        task_id="get_anon_tables",
        fivetran_connector=CONNECTOR_ID,
    )
    anonymize_tables = AnonymizationOperator.partial(
        task_id="anonymize_tables",
    ).expand(table=get_anon_tables.output)

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task")

    start_task() >> get_anon_tables >> anonymize_tables >> end_task()


main()
