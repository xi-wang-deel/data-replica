import subprocess
import logging
from datetime import datetime
from cryptography.fernet import Fernet
from airflow.models.variable import Variable
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.os_utils import get_current_folder_name
from maintenance.airflow.airflow_conns_and_vars.airflow_export_conns_and_vars.utils.utils import (
    encrypt_and_upload,
)


log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
}


@dag(
    dag_id=get_current_folder_name(),
    schedule="30 3 * * 6",  # every Saturday at 3:30 AM
    start_date=datetime(2025, 2, 20),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    doc_md=(
        "This dag exports the Airflow vars and connections to s3."
        "These files are encrypted using a generated Fernet key (stored in aws secrets)."
        "Run this on the current prod/dev airflow instances before upgrading."
    ),
    tags=["airflow", "upgrade"],
)
def main():

    @task
    def start():
        log.info("Starting the Airflow Export Connections and Variables Dag.")

    @task
    def end():
        log.info("Airflow Export Connections and Variables Dag completed.")

    @task
    def generate_fernet_key():
        """
        Generates a Fernet key and stores it in AWS Secrets.
        """
        log.info("Generating a Fernet key and storing it in AWS Secrets.")
        key = Fernet.generate_key()
        airflow_env = Variable.get("airflow_env", "dev")

        # write the key to the secrets manager
        Secrets.create_or_update_secret(f"{airflow_env}_fernet_key".upper(), key.decode())
        log.info("Fernet key generated and stored in AWS Secrets.")

    @task
    def export_vars():
        """
        Exports Airflow Variables, encrypts and uploads to s3.
        """
        log.info("Exporting Airflow Variables to s3.")
        file_path = "/tmp/airflow_vars.json"

        # execute the export variables command
        subprocess.run(["airflow", "variables", "export", file_path])
        encrypt_and_upload(file_path)

    @task
    def export_connections():
        """
        Exports Airflow Variables, encrypts and exports to s3.
        """
        log.info("Exporting Airflow Connections to s3.")
        file_path = "/tmp/airflow_connections.json"

        # execute the export connections command
        subprocess.run(["airflow", "connections", "export", file_path])
        encrypt_and_upload(file_path)

    start() >> generate_fernet_key() >> [export_vars(), export_connections()] >> end()


main()
