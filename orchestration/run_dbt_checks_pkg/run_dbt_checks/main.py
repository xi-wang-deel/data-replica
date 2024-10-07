import os
import argparse
import subprocess


def get_all_files(dbt_models_path=None):
    """
    Returns a list of all .sql, .md, and .yml files in the specified path.
    If no path is provided, it collects files from the entire project directory.

    Args:
        dbt_models_path (str, optional): The path to search for dbt model files. Defaults to None.

    Returns:
        list: A list of paths to the collected .sql, .md, and .yml files.
    """
    base_path = dbt_models_path if dbt_models_path else "."

    all_files = [
        os.path.join(dp, f) for dp, dn, filenames in os.walk(base_path)
        for f in filenames if f.endswith(('.sql', '.md', '.yml'))
    ]

    return all_files


def print_colored(message, color_code, end='\n'):
    """
    Prints a colored message to the console.

    Args:
        message (str): The message to print.
        color_code (str): The ANSI color code for formatting the output.
        end (str, optional): The string appended after the message. Defaults to a newline character.
    """
    print(f"{color_code}{message}\033[0m", end=end)


def run_tests(dbt_models, specific_test_file=None):
    """
    Runs specified dbt tests on the changed files.

    Args:
        dbt_models (list): A list of paths to the changed files to test.
        specific_test_file (str, optional): A specific test file to run. If provided, only this test will be executed.

    Returns:
        list: A log of the test results.
    """
    dbt_test_path = "orchestration/dbt_test"

    test_files_to_run = [
        "dbt_docs_test.py",
        "dbt_dir_test.py",
        "dbt_mandatory_tests_check.py",
        "dbt_schema_test.py",
        "dbt_configs_check.py",
        "dbt_ci_impact_analysis_config_test.py",
        "dbt_model_reference_test.py",
        "dbt_deprecation_test.py"
    ]

    # If a specific test file is provided, run only that file
    if specific_test_file:
        test_files_to_run = [specific_test_file]

    results_log = []

    for test_name in test_files_to_run:
        test_file = os.path.join(dbt_test_path, test_name)
        if os.path.isfile(test_file):
            print_colored(f"\nRunning test: {test_file}...", "\033[35m")

            result = subprocess.run(
                ['python3', test_file, " ".join(dbt_models)],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True
            )

            if result.returncode == 0:
                results_log.append(f"Test passed using {test_name}")
                print_colored(f"Test passed using {test_name}", "\033[32m")
            else:
                results_log.append(f"Test failed for {test_name}")
                print_colored(f"Test failed using {test_name}", "\033[31m")
                print(result.stderr)  # To print error messages

        else:
            results_log.append(f"Test file {test_file} not found. Skipping.")
            print_colored(f"Test file {test_file} not found. Skipping.", "\033[33m")

    return results_log


def parse_dbt_project():
    """
    Parses the dbt project to check for issues.

    Returns:
        bool: True if parse is successful, False otherwise.
    """
    print_colored("Parsing dbt project...", "\033[35m")

    parse_result = subprocess.run(
        ['dbt', 'parse'],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True
    )

    if parse_result.returncode != 0:
        print_colored("dbt parse failed. Aborting tests.", "\033[31m")
        print("Error output from dbt:")
        print(parse_result.stderr)  # Print the error message from dbt
        return False

    print_colored("dbt parse completed successfully", "\033[32m")
    return True


def main():
    """
    The main function to parse command-line arguments and execute dbt tests.
    """
    parser = argparse.ArgumentParser(
        description="Run dbt checks on all files or a specific directory.",
        epilog="Note: Options for -p and -t are available but not shown."
    )
    parser.add_argument(
        "-p",
        "--dbt-models-path",
        default='dbt/models/analytics/marts/data',
        help="Execute check on entire path for the dbt models. Default set to 'dbt/models/analytics/marts/data'"
    )
    parser.add_argument(
        "-t",
        "--test-file",
        help="Specify a single test file to run."
    )

    args = parser.parse_args()

    print_colored(f"Executing tests in directory: {os.path.abspath(args.dbt_models_path)}\n", "\033[34m")

    # Parse the dbt project before running tests, stop execution if parse fails
    if not parse_dbt_project():
        return

    all_files = get_all_files(dbt_models_path=args.dbt_models_path)

    if not all_files:
        print("No dbt files found.")
        return

    run_tests(dbt_models=all_files, specific_test_file=args.test_file)


if __name__ == "__main__":
    main()
