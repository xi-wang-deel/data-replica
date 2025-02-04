import sys
import argparse
from setup_files.utils.airflow_operations import setup_airflow
from setup_files.utils.docker_operations import setup_docker
from setup_files.utils.logging_operations import log


def main():
    """
    Main function to execute setup scripts for AWS MWAA local runner.
    This function parses command-line arguments to determine which setup function to execute.
    Available functions are:
    - setup_airflow: Sets up the Airflow environment.
    - setup_docker: Sets up the Docker environment.
    - stop_airflow: Stops the Airflow environment.
    Command-line Arguments:
    function_name (str): Name of the function to execute. Available functions: setup_airflow, setup_docker, stop_airflow
    Raises:
    SystemExit: If the provided function name is not found in the available functions.
    """

    functions = {
        "setup_airflow": setup_airflow,
        "setup_docker": setup_docker,
    }
    available_functions = list(functions.keys())
    parser = argparse.ArgumentParser(
        description="Setup script for AWS MWAA local runner."
    )
    parser.add_argument(
        "function_name",
        type=str,
        help="Name of the function to execute.",
        choices=available_functions,
    )
    args = parser.parse_args()

    if args.function_name in functions:
        functions[args.function_name]()
    else:
        log.error(f"Function '{args.function_name}()' not found.")
        parser.print_help()
        sys.exit(1)


if __name__ == "__main__":
    main()
