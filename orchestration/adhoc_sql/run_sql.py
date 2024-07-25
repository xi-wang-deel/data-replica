import os
import sys
import boto3
import logging
from typing import List
from dataclasses import dataclass


from orchestration.utils.github_utils import get_pr_files
from orchestration.utils.snowflake_utils import snowflake_connection, clone_db_for_pull_request
from orchestration.utils.secrets import (
    SCRIPT_PATH,
    AWS_ACCESS_KEY_ID,
    AWS_SECRET_ACCESS_KEY,
    AWS_REGION,
    AWS_BUCKET,
    AWS_BUCKET_KEY_PATH,
    GIT_BUILD_EVENT,
    PR_NUMBER,
    PROD_DBS,
)

pr_db = False


@dataclass
class file_atts:
    file_path: str

    def __post_init__(self):
        self.filename = os.path.basename(self.file_path)
        self.name, self.extension = os.path.splitext(self.filename)
        self.main_dir = self.file_path.split("/")[0]
        self.under_dags = self.file_path.split("/")[1].lower() == "dags"
        self.sub_dir = self.file_path.split("/")[2]

        if self.sub_dir == "sql" and self.under_dags:
            self.sql_dir = self.file_path.split("/")[3].lower()
        else:
            self.sql_dir = None


def main(folder_names: List[str]):
    global pr_db

    files = get_pr_files(["airflow"])
    if not files:
        logging.info("No airflow files to run!")
        return

    sql_files = [
        file_atts(file["filename"])
        for file in files["airflow"]
        if file["status"] != "removed" and file["filename"].endswith(".sql")
    ]

    sql_files = [
        f
        for f in sql_files
        if f.sql_dir and f.sql_dir in folder_names and f.extension == ".sql"
    ]

    if not sql_files:
        logging.info("No SQL files to run!")
        return

    if GIT_BUILD_EVENT == "pull_request" and any(
        f for f in sql_files if f.sql_dir == "adhoc" and f.extension == ".sql"
    ):
        clone_db_for_pull_request()
        pr_db = True

    s3 = boto3.resource(
        service_name="s3",
        region_name=AWS_REGION,
        aws_access_key_id=AWS_ACCESS_KEY_ID,
        aws_secret_access_key=AWS_SECRET_ACCESS_KEY,
    )

    return [process_file(f, s3) for f in sql_files]


def process_file(file: file_atts, s3):
    logging.info(f"Processing file {file.file_path}")

    if file.sql_dir == "adhoc" and GIT_BUILD_EVENT == "pull_request":
        try:
            meta = (  # noqa
                s3.Bucket(AWS_BUCKET)
                .Object(f"{AWS_BUCKET_KEY_PATH}/{file.filename}")
                .get()
            )
            raise ValueError(
                "One or more file names were already used. Please check"
                f" {file.filename}"
            )
        except:  # noqa
            logging.info(f"Found new file {file.filename}")

    try:
        conn = snowflake_connection()

        full_file_path = os.path.join(os.path.dirname(SCRIPT_PATH), file.file_path)
        run_sql(conn, full_file_path)

        if file.sql_dir == "adhoc" and GIT_BUILD_EVENT == "push":
            s3.Bucket(AWS_BUCKET).upload_file(
                Filename=full_file_path, Key=f"{AWS_BUCKET_KEY_PATH}/{file.filename}"
            )
            logging.info(f"Saved file {file.filename} in s3")
    finally:
        if conn is not None:
            conn.close()

    return


def run_sql(conn, file_path):
    global pr_db

    cur = conn.cursor()
    with open(file_path, "r", encoding="utf-8") as f:
        sql = f.read()

    # Set QA db
    if GIT_BUILD_EVENT == "pull_request":
        for db in PROD_DBS:
            if f"_{db}" in sql.lower():
                raise ValueError(
                    "Please only refer to production databases in your query. Do not"
                    " use dev_DBs"
                )

            if pr_db:
                sql = sql.lower().replace(db.lower(), f"PR{PR_NUMBER}_{db}")

    [cur.execute(qry) for qry in sql.strip().split(";") if qry]

    logging.info("Finish executing {}".format(os.path.basename(file_path)))
    return


if __name__ == "__main__":
    if len(sys.argv) > 1:
        folder_names = sys.argv[1].split("-")
        main(folder_names)
    else:
        raise ValueError("Please pass a folder name as a python arg")
