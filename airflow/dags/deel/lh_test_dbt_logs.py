import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.models import Variable
from airflow_utils import exe_cmd

# from dbt_utils import DBT_CONFIG
from slack_utils import slack_alert, slack_miss_sla
from aws_utils import S3Interface


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2021, 8, 11),
    "on_failure_callback": slack_alert,
    "retries": 0,
    "retry_delay": datetime.timedelta(minutes=1),
    "sla": datetime.timedelta(minutes=45),
}


def build_dbt_models(**context):
    def log_output(output, log_level="info"):
        """
         Logs the cmd output line by line
        This prevents the 256 kb per event limit on AWS cloud watch
        """
        for log_line in output.split("\n"):
            if log_level == "info":
                logging.info(log_line)
            elif log_level == "warning":
                logging.warning(log_line)

    dbt_home = Variable.get("dbt_home")
    manifest_file_path = f"{dbt_home}/target/manifest.json"
    run_results_file_path = f"{dbt_home}/target/run_results.json"
    returncode, output = exe_cmd(f"rm {manifest_file_path}")
    logging.info(output)
    returncode, output = exe_cmd(f"rm {run_results_file_path}")
    logging.info(output)
    command = "cp -R /usr/local/airflow/dags/dbt /tmp;\
    cd /tmp/dbt;\
    /usr/local/airflow/.local/bin/dbt --debug --use-experimental-parser --no-write-json build -s lh_dbt_logs_test \
    --profiles-dir /tmp/dbt --project-dir /tmp/dbt;"

    returncode, output = exe_cmd(command)
    s3 = S3Interface()
    s3.write(file_path="/tmp/dbt/target/manifest.json", key_folder="staging")
    s3.write(file_path="/tmp/dbt/target/run_results.json", key_folder="staging")
    logging.info(returncode)
    log_output(output)
    returncode, output = exe_cmd("pwd && ls")
    logging.info(returncode)
    log_output(output)


dag = DAG(
    dag_id="lh_test_dbt_logs",
    schedule_interval=None,
    tags=["raw", "fivetran", "deel_platform", "vitally"],
    default_args=default_args,
    description="Extract and load from deel databases",
    sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
)

build = PythonOperator(task_id="build_dbt", python_callable=build_dbt_models, dag=dag)
