import os
import sys
import subprocess
import time
from .common_functions import (
    run_command,
    get_airflow_version,
    kill_all_docker_containers,
    is_docker_running,
    AWS_MWAA_LOCAL_RUNNER_PATH,
)
from .logging_operations import log
from .file_operations import generate_files_from_templates

MWAA_AIRFLOW_PROJECT_NAME = f"aws-mwaa-local-runner-{get_airflow_version()}"
AIRFLOW_CONTAINER_NAME = f"{MWAA_AIRFLOW_PROJECT_NAME}-local-runner-1"


def build_image():
    """Build the Airflow image."""
    os.chdir(AWS_MWAA_LOCAL_RUNNER_PATH)
    log.info("Building the image, this may take a while...")
    command = "./mwaa-local-env build-image"
    run_command(command, output_console=True)


def start_airflow():
    """Starts the airflow docker container in an independent process"""
    os.chdir(AWS_MWAA_LOCAL_RUNNER_PATH)
    return subprocess.Popen(
        ["./mwaa-local-env", "start"],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        start_new_session=True,
    )


def stop_airflow():  # airflow_process):
    """Send a control+c to the airflow process to stop it."""
    try:
        os.chdir(AWS_MWAA_LOCAL_RUNNER_PATH)
        cmd = f"docker-compose -p {MWAA_AIRFLOW_PROJECT_NAME} -f ./docker/docker-compose-local.yml down"
        log.info("Stopping Airflow...")
        run_command(cmd, output_console=True)
        log.info("Airflow stopped successfully.")
    except Exception as e:
        log.error(f"Failed to stop Airflow: {e}")


def wait_airflow_start():
    """Wait for the airflow container to start."""
    while True:
        try:
            run_command(f"docker exec -it {AIRFLOW_CONTAINER_NAME} airflow db check")
            time.sleep(3)
            break
        except Exception:
            log.info("Airflow is not ready yet, waiting...")
            time.sleep(3)
    log.info("Airflow is ready!")


def load_airflow_variables():
    """Import the airflow variables."""
    os.chdir(AWS_MWAA_LOCAL_RUNNER_PATH)
    log.info("loading airflow variables...")
    run_command("./mwaa-local-env import-vars")
    log.info("Airflow variables loaded successfully!")


def load_airflow_connections():
    """Import the airflow connections."""
    os.chdir(AWS_MWAA_LOCAL_RUNNER_PATH)
    log.info("loading airflow connections...")
    run_command("./mwaa-local-env import-connections")
    log.info("Airflow connections loaded successfully!")


def setup_airflow():
    """Setup the airflow instance."""
    user_input = input(
        """
            Setup Airflow. Before proceeding make sure:
            - You ran the setup_docker script
            - Setup Rancher preferences according to the README instructions
            - You have the .env filled with the required user input variables
            It is recommended to disconnect from VPN before running this script.

            This script will:
            1. Kill all running Docker containers
            2. Generate the Airflow connections and variables files
            3. Build the Airflow image
            4. Set the Airflow variables and connections

            Do you want to proceed? (y/n): """
    )
    if user_input.lower() != "y":
        sys.exit(1)
    if not is_docker_running():
        log.error("Docker is not running. Please start Rancher and try again.")
        sys.exit(1)
    kill_all_docker_containers()
    generate_files_from_templates()
    build_image()
    start_airflow()
    wait_airflow_start()
    load_airflow_connections()
    load_airflow_variables()
    stop_airflow()
    log.info("Airflow setup completed successfully.")
    log.info("Run './mwaa-local-env start' to start the Airflow container.")


if __name__ == "__main__":
    pass
