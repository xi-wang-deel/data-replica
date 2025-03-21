import subprocess
import logging
from datetime import datetime
from cryptography.fernet import Fernet
from airflow.models.param import Param
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.aws_utils import Secrets, S3Interface
from deel_custom_packages.utils.os_utils import get_current_folder_name, OSUtils


log = logging.getLogger("airflow.task")
default_args = {
    "owner": get_owner("data_platform"),
}


def decrypt_file(file_name, airflow_env):
    """Decrypts a file using a Fernet key stored in AWS Secrets.
    Args:
        file_name (str): The name of the file to decrypt.
        airflow_env (str): The airflow environment (dev/prod). This is taken from the dag params.
    """
    airflow_folder = "airflow" if airflow_env == "prod" else f"airflow_{airflow_env}"
    s3_key = f"{airflow_folder}/airflow_configs"
    worker_file_path = f"/tmp/{file_name}"

    fernet_key = Secrets.get_secret(f"{airflow_env}_fernet_key".upper()).encode()
    data = S3Interface(bucket_name="deel-data").read(s3_key, file_name)
    fernet = Fernet(fernet_key)

    # decrypt the connections
    data = fernet.decrypt(data)
    with open(worker_file_path, "wb") as f:
        f.write(data)
    return worker_file_path


@dag(
    dag_id=get_current_folder_name(),
    schedule=None,
    start_date=datetime(2025, 2, 20),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    default_args=default_args,
    tags=["airflow", "upgrade", "import"],
    params={"airflow_env": Param("dev", type="string", enum=["dev", "prod"])},
    doc_md=(
        "This dag exports the Airflow vars and connections to s3. "
        "These files are encrypted using a generated Fernet key (stored in aws secrets). "
        "Run this on the current prod/dev airflow instances before upgrading."
    ),
)
def main():

    @task
    def start():
        log.info("Starting the Airflow Export Connections and Variables Dag.")

    @task
    def end():
        log.info("Airflow Export Connections and Variables Dag completed.")

    @task
    def import_connections(params):
        """
        Gets the connections from s3, decrypts and imports them into Airflow.
        """
        log.info("Importing Airflow Connecitons.")
        # decrypt the connections
        file_path = decrypt_file("airflow_connections.json", params["airflow_env"])
        try:
            subprocess.run(["airflow", "connections", "import", file_path])
        except Exception as e:
            raise e
        finally:
            OSUtils.remove_file(file_path)

    @task
    def import_variables(params):
        """
        Gets the variables from s3, decrypts and imports them into Airflow.
        """
        log.info("Importing Airflow Variables.")

        # decrypt the connections
        file_path = decrypt_file("airflow_vars.json", params["airflow_env"])
        try:
            subprocess.run(["airflow", "variables", "import", file_path])
        except Exception as e:
            raise e
        finally:
            OSUtils.remove_file(file_path)

    start() >> [import_variables(), import_connections()] >> end()


main()
