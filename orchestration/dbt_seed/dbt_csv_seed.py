import logging
import os

from orchestration.utils.github_utils import get_pr_files, exe_cmd

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(name)s %(levelname)s: %(message)s"
)
log = logging.getLogger(__name__)


def main():
    dbt_new_files = pr_dbt_files()
    if not dbt_new_files:
        log.info("No dbt csv files to seed. Exiting..")
        exit()
    log.info("preparing seed command")
    seed_csv(get_command(dbt_new_files))
    return


def pr_dbt_files() -> tuple:
    """Get the dbt files from the pull request"""
    wanted = ["data"]
    dbt_files = []
    files = get_pr_files(["dbt"])
    if not files:
        return
    for file in files["dbt"]:
        file_parts = file["filename"].split("/")
        if (
            file["status"] != "removed"
            and file_parts[1] in wanted
            and file_parts[-1][-4:] == ".csv"
        ):
            dbt_files.append(os.path.splitext(os.path.basename(file))[0])  # the file name without extension
    return dbt_files


def get_command(dbt_files):
    """Get the command for dbt seed"""
    return f"dbt seed --full-refresh -s {' '.join(dbt_files)}"


def seed_csv(command_str):
    """Run the csv seed for dbt changes"""

    if command_str:
        dbt_cmd = """
        #!/usr/bin/env bash
        set -e
        """
        dbt_cmd += command_str
        log.info("Running DBT command " + dbt_cmd)
        exe_cmd("dbt_seed", dbt_cmd)


if __name__ == "__main__":
    main()
