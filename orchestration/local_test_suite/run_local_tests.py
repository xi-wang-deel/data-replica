#!/usr/bin/env python3
import subprocess
import os
import sys


def main():
    # Get the directory of this script
    script_dir = os.path.dirname(os.path.abspath(__file__))

    # Path to the bash script (in the same directory as this Python script)
    bash_script = os.path.join(script_dir, 'local_test_suite.sh')

    if not os.path.isfile(bash_script):
        print(f"Error: Could not find local_test_suite.sh at {bash_script}")
        sys.exit(1)

    # Change the working directory to the orchestration directory (parent of script_dir)
    orchestration_dir = os.path.dirname(os.path.dirname(script_dir))
    os.chdir(orchestration_dir)

    print(f"Running bash script: {bash_script}")
    print(f"Current working directory: {os.getcwd()}")

    try:
        # Run the bash script
        subprocess.run(['bash', bash_script], check=True)
    except subprocess.CalledProcessError as e:
        print(f"Error running the bash script: {e}")
        sys.exit(1)


if __name__ == '__main__':
    main()
