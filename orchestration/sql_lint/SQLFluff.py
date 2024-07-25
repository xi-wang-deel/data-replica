import logging

from orchestration.utils.dbt_utils import update_dbt_profile
from orchestration.utils.github_utils import get_pr_files
from orchestration.utils.secrets import PR_NUMBER


def main():
    """Run SQLFluf for the desired files"""

    with open("fluff.sh", "w+") as f:
        f.write("echo 'Nothing to lint.'")

    pr_files = get_pr_files(["dbt"])
    if "dbt" not in pr_files:
        logging.info("No dbt files to lint")
        return

    files = [
        file["filename"]
        for file in pr_files["dbt"]
        if file["status"] != "removed" and file["filename"].endswith(".sql")
    ]

    if not files:
        logging.info("No .sql files to lint")
        return

    file_str = " ".join(files).replace("dbt/", "")
    fluff_cmd = f"""
    #!/usr/bin/env bash
    set -e
    cd dbt; dbt deps; sqlfluff lint {file_str}
    """
    db_prefix = f"PR{PR_NUMBER}_"
    logging.info("Linting files:\n{}".format("\n".join(files)))
    update_dbt_profile(file_path="dbt/profiles.yml", db_prefix=db_prefix)

    # not using exe_cmd() as it truncates errors. writing data to sh file and executing it from the shell
    # so we get the whole output.
    with open("fluff.sh", "w+") as f:
        f.write(fluff_cmd)

    return


if __name__ == "__main__":
    main()
