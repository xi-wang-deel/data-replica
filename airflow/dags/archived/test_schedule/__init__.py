# import time
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from datetime import datetime
from deel_custom_packages.utils.aws_utils import S3Interface
from deel_custom_packages.utils.os_utils import get_current_folder_name


def log_home():
    MANIFEST_FILE_PATH = "/usr/local/airflow/dags/dbt/target/manifest.json"
    RUN_RESULTS_FILE_PATH = "/usr/local/airflow/dags/dbt/target/run_results.json"
    logging.info("MANIFEST " + MANIFEST_FILE_PATH)
    logging.info("RUN RESULTS " + RUN_RESULTS_FILE_PATH)
    # timestamp = int(time.time())
    s3 = S3Interface()
    s3.write(MANIFEST_FILE_PATH, "staging")
    s3.write(RUN_RESULTS_FILE_PATH, "staging")

    # get manifest data
    # with open(MANIFEST_FILE_PATH, "r") as f:
    #     manifest_data = f.read()
    # with open(
    #     f"/usr/local/airflow/dags/dbt/target/manifest_{timestamp}.json", "w"
    # ) as f:
    #     f.write(manifest_data)
    #
    # with open(RUN_RESULTS_FILE_PATH, "r") as f:
    #     run_results = f.read()
    # with open(
    #     f"/usr/local/airflow/dags/dbt/target/run_results_{timestamp}.json", "w"
    # ) as f:
    #     f.write(run_results)


# Define the DAG
dag = DAG(
    dag_id=get_current_folder_name(),  # test_testo,
    schedule_interval=None,  # Cron expression for the schedule
    start_date=datetime(2023, 1, 1),
    catchup=False,
)

# Define the tasks
start_task = PythonOperator(task_id="start_task", dag=dag, python_callable=log_home)
# ... add your other tasks here ...

# Define the task dependencies
start_task
