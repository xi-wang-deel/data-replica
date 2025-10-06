from airflow import settings
from airflow.decorators import dag, task, task_group
from airflow.models import (
    DagModel,
    DagRun,
    Log,
    SlaMiss,
    RenderedTaskInstanceFields,
    TaskFail,
    TaskInstance,
    TaskReschedule,
    XCom,
)
from dag_owners.owners import get_owner
from datetime import datetime
from pendulum import duration
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from maintenance.airflow.airflow_cleanup.utils import dagrun_maxdate
import logging

log = logging.getLogger("airflow.task")


default_args = {
    "owner": get_owner("data_platform"),
    "retries": 1,
    "retry_delay": duration(minutes=5),
}

OBJECTS_TO_CLEAN = [
    [DagModel, DagModel.last_parsed_time],
    [DagRun, DagRun.execution_date],
    [Log, Log.dttm],
    [SlaMiss, SlaMiss.execution_date],
    [RenderedTaskInstanceFields, RenderedTaskInstanceFields.execution_date],
    [TaskFail, TaskFail.start_date],
    [TaskInstance, TaskInstance.execution_date],
    [TaskReschedule, TaskReschedule.execution_date],
    [XCom, XCom.execution_date],
]
OBJECTS_TO_CLEAN_DICT = [
    {"airflow_db_model": db_object[0], "age_check_column": db_object[1]}
    for db_object in OBJECTS_TO_CLEAN
]


@dag(
    dag_id=get_current_folder_name(),
    schedule="0 0 * * *",
    start_date=datetime(2024, 9, 2),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    description="Cleanup Airflow DB",
    tags=["maintenance", "airflow"],
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    @task_group()
    def cleanup_airflow_objects(db_objects):
        tasks = []
        for db_object in db_objects:
            airflow_object = db_object["airflow_db_model"].__name__
            task_id = f"cleanup_{airflow_object}".lower()

            @task(task_id=task_id)
            def cleanup(object):
                log.info(f"working on {object['airflow_db_model'].__name__}")
                session = settings.Session()
                airflow_db_model = object["airflow_db_model"]
                age_check_column = object["age_check_column"]
                dags = dict(sorted(dagrun_maxdate().items()))
                for dag_id, max_date in dags.items():
                    query = session.query(airflow_db_model).filter(
                        airflow_db_model.dag_id == dag_id,
                        age_check_column < max_date
                    )
                    result = query.all()
                    if result:
                        log.info(
                            f"Deleting {airflow_db_model.__name__} for dag {dag_id} older than"
                            f" {max_date.strftime('%Y-%m-%d')}"
                        )
                        query.delete(synchronize_session=False)

                        session.commit()

                    else:
                        log.info(
                            f"No {airflow_db_model.__name__} for dag {dag_id} older than"
                            f" {max_date.strftime('%Y-%m-%d')}"
                        )

            tasks.append(cleanup(object=db_object))

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task")

    t_cleanup_airflow_objects = cleanup_airflow_objects(OBJECTS_TO_CLEAN_DICT)

    start_task() >> t_cleanup_airflow_objects >> end_task()


main()
