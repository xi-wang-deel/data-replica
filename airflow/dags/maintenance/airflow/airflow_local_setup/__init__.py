"""
This DAG sets connections and variables required to run Airflow locally. Ideally this should only be run once,
but running it severally has no impact on the local environment.
"""
from airflow.models import Variable
from airflow.models.connection import Connection
from airflow.decorators import dag, task
from airflow import settings
from dag_owners.owners import get_owner
from datetime import datetime, timedelta
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name
from maintenance.airflow.airflow_local_setup.utils import connections, variables
import logging


log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 7, 1),
    "retries": 1,
    "on_failure_callback": slack.send_dag_failure_alert,
    "retry_delay": timedelta(minutes=1),
}


@dag(
    dag_id=get_current_folder_name(),  # airflow_local_setup
    schedule_interval=None,
    max_active_runs=1,
    catchup=False,
    tags=["airflow", "connections"],
    default_args=default_args,
    description="Import Airflow Connections",
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting task")

    @task
    def create_connections():
        """
        Create Airflow connections
        """
        if is_prod():
            return "This DAG should only be run locally."
        else:
            session = settings.Session()
            for conn in connections:
                existing_conn = session.query(Connection).filter(Connection.conn_id == conn["conn_id"]).first()
                if not existing_conn:
                    new_conn = Connection(
                        conn_id=conn["conn_id"],
                        conn_type=conn["conn_type"],
                        host=conn.get("host"),
                        schema=conn.get("schema"),
                        login=conn.get("login"),
                        password=conn.get("password"),
                        extra=conn.get("extra")
                    )
                    session.add(new_conn)
                    session.commit()
                    log.info(f"Connection {conn['conn_id']} created.")
                else:
                    log.info(f"Connection {conn['conn_id']} already exists.")
            session.close()

    @task
    def set_variables():
        """
        Set variables
        """
        if is_prod():
            return "This DAG should only be run locally."
        else:
            for key, value in variables.items():
                Variable.set(key, value)
                log.info(f"Variable {key} set to {value}.")

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("DAG run successfully.")

    t_start_task = start_task()
    t_create_connections = create_connections()
    t_set_variables = set_variables()
    t_end_task = end_task()

    t_start_task >> [t_create_connections, t_set_variables] >> t_end_task


main()
