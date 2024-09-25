#!/usr/bin/env python3
import subprocess
import os
import sys
import argparse


def find_dbt_directory(start_dir):
    """
    Find the dbt directory by traversing up the directory tree.
    """
    current_dir = start_dir
    while current_dir != '/':
        dbt_dir = os.path.join(current_dir, 'dbt')
        if os.path.isdir(dbt_dir):
            return dbt_dir
        current_dir = os.path.dirname(current_dir)
    return None


def main():
    # Create an argument parser
    parser = argparse.ArgumentParser(description="Run local tests with optional dbt parse and SQLFluff fix.")
    parser.add_argument('-p', '--parse', action='store_true', help="Run dbt parse before tests")
    parser.add_argument('-f', '--fix', action='store_true', help="Run SQLFluff fix on failed SQL models")
    parser.add_argument('-i',
                        '--impact',
                        action='store_true',
                        help="Run Impact Analysis Script for modified SQL models"
                        )

    # Parse arguments
    args = parser.parse_args()

    # Get the directory of this script
    script_dir = os.path.dirname(os.path.abspath(__file__))

    # Path to the bash script (in the same directory as this Python script)
    bash_script = os.path.join(script_dir, 'local_test_suite.sh')

    if not os.path.isfile(bash_script):
        print(f"Error: Could not find local_test_suite.sh at {bash_script}")
        sys.exit(1)

    # Find the dbt directory
    dbt_dir = find_dbt_directory(script_dir)
    if not dbt_dir:
        print("Error: Could not find dbt directory")
        sys.exit(1)

    # Prepare the command
    command = ['bash', bash_script]

    # Add the -p flag if --parse was specified
    if args.parse:
        command.append('-p')

    # Add the -f flag if --fix was specified
    if args.fix:
        command.append('-f')

    # Add the -ia flag if --impact-analysis was specified
    if args.impact:
        command.append('-i')

    # Add the path to the dbt directory
    command.extend(['--dbt-dir', dbt_dir])

    try:
        # Bash script needs to be executed from data/ directory in order for paths in local_test_suite.sh to be found
        data_dir = os.path.abspath(os.path.join(dbt_dir, os.pardir))
        subprocess.run(command, check=True, cwd=data_dir)
    except subprocess.CalledProcessError as e:
        print(f"Error running the bash script: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()
