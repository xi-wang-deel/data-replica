import datetime
import logging
import os
from pathlib import Path
from airflow import DAG
from airflow.models import Variable
from airflow.exceptions import AirflowException
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.aws_utils import S3Interface, log_output
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.airflow_utils import exe_cmd


def main() -> str:

    DBT_TARGET_PATH = os.getenv("DBT_TARGET_PATH")
    return_code, output = exe_cmd("dbt docs generate")
    log_output(output)
    if return_code != 0:
        raise AirflowException("dbt docs generate failed!")

    # Write docs to s3
    bucket_name = Variable.get("s3-bucket-dbt-docs")
    s3 = S3Interface(bucket_name)

    dbt_files = ["catalog.json", "manifest.json", "run_results.json", "index.html"]

    not_found = []
    for file_name in dbt_files:
        file_path = Path(os.path.join(DBT_TARGET_PATH, file_name))

        if not file_path.exists():
            not_found.append(file_name)
            logging.info(f"File not found {file_name}")
            continue

        logging.info(f"Writing File to S3 {file_name}")

        extra_args = {"ContentType": "text/html"} if file_name == "index.html" else None
        s3.write(file_path=file_path, replace=True, extra_args=extra_args)
    return "\nThere were {} files not found: \n{}".format(
        len(not_found), "\n".join(not_found)
    )


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "on_failure_callback": slack.send_dag_failure_alert,
    "start_date": datetime.datetime(2021, 8, 29),
}

dag = DAG(
    dag_id=get_current_folder_name(),  # dbt_refresh_docs",
    schedule_interval="0 */6 * * *",
    default_args=default_args,
    tags=["dbt", "maintenance"],
    description="Move dbt docs to s3",
    catchup=False,
)


export_dbt_docs = PythonOperator(
    task_id="export_dbt_docs", dag=dag, python_callable=main
)

export_dbt_docs
