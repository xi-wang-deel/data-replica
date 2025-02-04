import os
from pathlib import Path
import subprocess
from .logging_operations import log


AWS_MWAA_LOCAL_RUNNER_PATH = Path(__file__).resolve().parents[2]
TEMPLATES_PATH = os.path.join(AWS_MWAA_LOCAL_RUNNER_PATH, "setup_files", "templates")
DEEL_AIRFLOW_PATH = os.path.join(AWS_MWAA_LOCAL_RUNNER_PATH, "deel-airflow")
ENV_FILE_PATH = os.path.join(os.path.dirname(AWS_MWAA_LOCAL_RUNNER_PATH), ".env")


def replace_value(value):
    """Replace placeholders in the template with environment variable values."""
    if isinstance(value, str) and value.startswith("$"):
        env_var = value[1:]
        env_var_value = os.getenv(env_var, value)
        # the variable value is a shell command, run it and capture the output
        if env_var_value.startswith("$(") and env_var_value.endswith(")"):
            env_var_value = run_command(env_var_value[2:-1])
        return env_var_value
    return value


def replace_placeholders_in_dict(d):
    """Recursively replace placeholders in a dictionary."""
    for key, value in d.items():
        if isinstance(value, dict):
            replace_placeholders_in_dict(value)
        else:
            d[key] = replace_value(value)


def get_airflow_version():
    """
    Retrieves the Airflow version from the VERSION file and formats it by replacing dots with underscores.
    """
    path = os.path.join(AWS_MWAA_LOCAL_RUNNER_PATH, "VERSION")
    with open(path, "r") as f:
        airflow_version = f.read().strip().replace(".", "_")
    return airflow_version


def is_app_installed(app_name):
    # Use the 'ls' command to list files in the /Applications directory
    result = run_command("ls /Applications", output_console=False)
    # Check if the app name is in the output
    return app_name in result


def kill_all_docker_containers():
    if not run_command("docker ps -q"):
        log.info("No running Docker containers found.")
        return
    log.info("Killing all running Docker containers...")
    run_command("docker kill $(docker ps -q)", check=False)


def run_command(command, output_console=False, check=True):
    """Run a shell command and return the output."""
    try:
        stdout = None if output_console else subprocess.PIPE
        stderr = None if output_console else subprocess.PIPE

        result = subprocess.run(
            command, shell=True, check=check, stdout=stdout, stderr=stderr
        )
        if result.stdout:
            return result.stdout.decode()
    except Exception as e:
        raise Exception(e.stderr.decode())


def is_docker_running():
    """Check if Docker is running."""
    try:
        run_command("docker ps")
        log.info("Docker is running.")
        return True
    except Exception:
        log.info("Docker is not running.")
        return False
