import datetime
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.os_utils import get_current_folder_name, delete_files
from send.send_eor_ftp.utils import load_provider_ftp, providers


default_args = {
    "owner": get_owner("data_science"),
    "depends_on_past": False,
    "start_date": datetime.datetime(2021, 11, 3),
    "email": ["anthony@letsdeel.com"],
    "email_on_failure": False,
    "on_failure_callback": slack.send_dag_failure_alert,
}


@dag(
    dag_id=get_current_folder_name(),  # send_eor_ftp
    schedule_interval="30 03 * * *",  # 03:30 UTC, 11:30pm Canada time
    tags=["ftp", "operations", "eor"],
    default_args=default_args,
    description="Send EOR looks via FTP",
    catchup=False,
)
def main():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        log.info("starting DAG")

    @task()
    def send_files(**kwargs):
        load_provider_ftp(**kwargs)
        delete_files(file_patterns=kwargs["file_pattern"])

    @task()
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        log.info("ending task successfully")

    send_files_tasks = []
    for provider, details in providers.items():
        task_id = f"{details['type']}_{provider}"
        config = {"provider": provider, "file_pattern": details["file_pattern"]}
        send_files_tasks.append(send_files.override(task_id=task_id.lower())(**config))

    start_task() >> send_files_tasks >> end_task()


main()
