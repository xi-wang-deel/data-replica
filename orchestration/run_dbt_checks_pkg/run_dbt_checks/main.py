import os
import re
import sys
import argparse
import subprocess
from orchestration.utils.github_utils import comment_on_pr

colors = {
    "RED": "\033[31m",
    "GREEN": "\033[32m",
    "YELLOW": "\033[33m",
    "BLUE": "\033[34m",
    "MAGENTA": "\033[35m",
    "CYAN": "\033[36m",
    "WHITE": "\033[37m"
}


def print_colored(message, color_code, end='\n'):
    """
    Prints a message in a specified color to the console.

    Parameters:
    - message (str): The text to print.
    - color_code (str): ANSI escape code for the color.
    - end (str): String appended after the message (default: newline).
    """
    print(f"{color_code}{message}\033[0m", end=end)


def get_filepath_models(dbt_filepath=None):
    """
    Returns a list of all .sql, .md, and .yml files in the specified directory.

    The function searches the given directory (or the current directory if none is provided)
    and collects paths to all files with the extensions .sql, .md, and .yml.

    Parameters:
        dbt_filepath (str, optional): The directory to search. Defaults to the current directory.

    Returns:
        list: A list of file paths for matching files.
    """
    base_path = dbt_filepath if dbt_filepath else "."

    all_files = [
        os.path.join(dp, f) for dp, dn, filenames in os.walk(base_path)
        for f in filenames if f.endswith(('.sql', '.md', '.yml'))
    ]
    dbt_files = [f for f in all_files if f.startswith("dbt/models/")]

    return dbt_files


def get_changed_models():
    """
    Returns a list of changed dbt models by checking the Git repository.

    This function runs a Git command to retrieve the names of files that have changed
    compared to the master branch, as well as any untracked files. It filters the
    results to include only those files that are part of the dbt directory structure.

    Returns:
        list: A list of file paths representing the changed dbt models.
    """
    result = subprocess.run(
        "git diff --name-only master && git ls-files --others --exclude-standard",
        shell=True, capture_output=True, text=True
    )

    changed_files = result.stdout.strip().splitlines()
    changed_models = [f for f in changed_files if f.startswith("dbt/models/")]

    return changed_models


def print_dbt_files(files, message):
    """
    Prints a formatted list of dbt files with a specified message.

    This function displays a message in blue, followed by a
    formatted list of dbt model files, each prefixed with a bullet point
    and printed in green. It only includes files that reside within the
    "dbt/models/" directory.

    Args:
        files (list): A list of file paths to be printed.
        message (str): The message to display above the list of files.
    """
    print_colored(message, colors["BLUE"])

    for file in files:
        if file.startswith("dbt/models/"):
            print_colored(f"  • {file}", colors["GREEN"])


def parse_dbt_project():
    """Parses the dbt project to check for configuration issues.

    Runs the `dbt parse` command and checks the output for errors.
    If parsing fails, prints the error message and returns False.
    If successful, indicates completion and returns True.
    """
    print_colored("Parsing dbt project...", colors["MAGENTA"])

    parse_result = subprocess.run(
        ['dbt', 'parse'],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True
    )

    if parse_result.returncode != 0:
        print_colored("dbt parse failed. Aborting tests.", colors["RED"])
        print("Error output from dbt:")
        print(parse_result.stderr)  # Print the error messages from dbt
        return False

    print_colored("dbt parse completed successfully", colors["GREEN"])
    return True


# Dictionary to categorize tests
# Utilize the key to define the file with data/orchestration
# Utilize the nested dictionary to define the status - active/test/disabled, and type - error/warning
test_categories = {
    "dbt_test/dbt_deprecation_test.py": {"status": "active", "type": "error"},
    "dbt_test/dbt_docs_test.py": {"status": "active", "type": "error"},
    "dbt_test/dbt_structure_check.py": {"status": "active", "type": "error"},
    "dbt_test/dbt_syntax_check.py": {"status": "active", "type": "error"},
    "dbt_test/dbt_yml_check.py": {"status": "active", "type": "error"},
    "dbt_test/dbt_materialization_check.py": {"status": "active", "type": "warning"},
    "dbt_test/dbt_model_reference_test.py": {"status": "active", "type": "warning"},
    "dbt_test/dbt_pdh_models_validation.py": {"status": "active", "type": "error"},
    "dbt_test/dbt_yml_column_definition.py": {"status": "active", "type": "warning"},
    "dbt_test/dbt_project_models_owner_meta_tags.py": {"status": "active", "type": "error"},
}


def run_tests(dbt_models, specific_test_file=None, test_status="all", test_type="all"):
    """
    Runs specified dbt tests on the given models and returns failed tests.

    Args:
        dbt_models (list): List of dbt models to test.
        specific_test_file (str, optional): A specific test file to run. Overrides test_status and test_type.
        test_status (str, optional): Status of tests to run: 'active', 'test', 'disabled', or 'all'. Defaults to 'all'.
        test_type (str, optional): Type of tests to run: 'error', 'warning', or 'all'. Defaults to 'all'.

    Returns:
        list: Names of tests that failed.
    """
    dbt_test_path = "orchestration"

    # Filter tests based on their status and type
    if specific_test_file:
        test_files_to_run = [specific_test_file]
    else:
        test_files_to_run = [test for test, properties in test_categories.items()
                             if (test_status == "all" or properties["status"] == test_status)
                             and (test_type == "all" or properties["type"] == test_type)]
    results_log = []
    failed_tests = []
    test_output = []

    for test_name in test_files_to_run:
        test_file = os.path.join(dbt_test_path, test_name)
        if os.path.isfile(test_file):
            print_colored(f"\nRunning test {test_file}...", colors["MAGENTA"])

            result = subprocess.run(
                ['python3', test_file, " ".join(dbt_models)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.PIPE,
                text=True
            )

            if result.returncode == 0:
                results_log.append(f"Test passed using {test_name}")
                print_colored(f"Test passed using {test_name}", colors["GREEN"])
            else:
                # Determine the test type for appropriate emoji
                test_properties = test_categories.get(test_name, {})

                results_log.append(f"Test failed for {test_name}")

                # todo: (186-194) this is a temporary solution to mute a line from the log function containing severity
                # Define a regex pattern to match log lines that start with a timestamp
                timestamp_pattern = r"^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2},\d{3}"
                # Strip the stderr and split into individual lines
                stderr_output = result.stderr.strip()
                # Split the stderr output by lines and filter out lines matching the log pattern
                filtered_output = "\n".join(
                    line for line in stderr_output.splitlines() if not re.match(timestamp_pattern, line))
                indented_output = "\n".join(f"  {line}" for line in filtered_output.splitlines())

                # Log output with emoji based on test type
                if test_properties.get("type") == "error":
                    test_output.append(f"\n❌ Test failed for {test_name}\n{indented_output}\n")
                elif test_properties.get("type") == "warning":
                    test_output.append(f"\n⚠️️ Warning for {test_name}\n{indented_output}\n")

                print_colored(f"Test failed using {test_name}", colors["RED"])
                print(result.stderr.strip())
                failed_tests.append(test_name)

        else:
            results_log.append(f"Test file {test_file} not found. Skipping.")
            print_colored(f"Test file {test_file} not found. Skipping.", colors["YELLOW"])

    return failed_tests, test_output


def main():
    """Main function to parse command-line arguments and execute dbt tests.

    This function handles various options for executing dbt checks on files,
    including specifying a directory, listing specific files, or running
    tests on changed files. It can also trigger the dbt parse step before
    running the tests.

    Command-line arguments:
        -f, --dbt-filepath: Path to the dbt models directory (default: 'dbt/models/analytics/marts').
        -t, --test-file: Specify a single test file to run.
        -c, --changed-files: Run tests only on changed files.
        -l, --list-file: Provide a list of specific files to treat as changed.
        -p, --parse: Trigger dbt parse step before running tests.
        -s, --status: Specify the status of tests to run ('all', 'active', 'disabled', 'test'; default: 'active').
        --type: Type of dbt check and alert style  ('all', 'error', 'warning'; default: 'all').
        --ci: Argument for ONLY CI execution. Used to signal PR comment.

    Exits with status code 1 if any tests fail.
    """
    parser = argparse.ArgumentParser(
        description="Run dbt checks on all files or a specific directory.",
        epilog="Note: Options for -p, -t, --changed-files, --list-file, and --parse are available."
    )
    parser.add_argument(
        "-f",
        "--dbt-filepath",
        default='dbt/models/analytics/marts/data',
        help="Execute check on entire path for the dbt models. Default set to 'dbt/models/analytics/marts/data'."
    )
    parser.add_argument(
        "-t",
        "--test-file",
        help="Specify a single test file to run."
    )
    parser.add_argument(
        "-c",
        "--changed-files",
        action="store_true",
        help="Only run tests on changed files (if this flag is set)."
    )
    parser.add_argument(
        "-l",
        "--list-file",
        nargs='+',
        help="Provide a list of specific files to treat as changed files."
    )
    parser.add_argument(
        "-p",
        "--parse",
        action="store_true",
        help="Trigger the dbt parse step before running tests."
    )
    parser.add_argument(
        "-s",
        "--status",
        choices=['all', 'active', 'disabled', 'test'],
        default='active',
        help="Specify the status of tests to run. Options: 'all' (default) or 'active'."
    )
    parser.add_argument(
        "--ci",
        action="store_true",
        help="Argument for ONLY CI execution. Used to signal PR comment."
    )
    parser.add_argument(
        "--type",
        choices=['all', 'error', 'warning'],
        default='all',
        help="Specify the type of tests to run. Options: 'all' (default), 'error', or 'warning'."
    )

    args = parser.parse_args()

    # Determine the list of dbt files to process
    if args.list_file:
        dbt_files = [f for f in args.list_file if f.startswith("dbt/models/")]
        if not dbt_files:
            print_colored("No changed dbt files found.", colors["YELLOW"])
            sys.exit(0)
        print_dbt_files(dbt_files, "Provided file list:")
    elif args.changed_files:
        dbt_files = get_changed_models()
        if not dbt_files:
            print_colored("No changed dbt files found.", colors["YELLOW"])
            sys.exit(0)
        print_dbt_files(dbt_files, "Changed dbt files:")
    else:
        print_colored(f"Executing tests in directory: {os.path.abspath(args.dbt_filepath)}\n", colors["BLUE"])
        dbt_files = get_filepath_models(dbt_filepath=args.dbt_filepath)
        if not dbt_files:
            print_colored("No changed dbt files found.", colors["YELLOW"])
            sys.exit(0)

    # Run dbt parse if the --parse flag is set
    if args.parse:
        if not parse_dbt_project():
            return

    # Run tests on the collected dbt models and capture failing tests
    failing_tests, test_output = run_tests(
        dbt_models=dbt_files,
        specific_test_file=args.test_file,
        test_status=args.status,
        test_type=args.type
    )

    output_messages = ""

    # Exit with status code 1 if any test failed
    if failing_tests:
        print_colored("\ndbt Check Summary:", colors["MAGENTA"], end="")
        print_colored(f" {len(failing_tests)} test(s) failed", colors["RED"])

        print_colored("Failing tests:", colors["RED"])
        for test in failing_tests:
            print_colored(f"- {test}", colors["RED"])

        for output in test_output:
            output_messages += f"{output}\n"  # append error output to create messages

        output_messages += (
            "See more details about our "
            "[dbt Validation Checks](https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/README.md)."
        )

        if args.ci:
            comment_on_pr(comment_body=output_messages)
        sys.exit(1)
    else:
        print_colored("\nAll tests passed.", colors["GREEN"])


if __name__ == "__main__":
    main()
