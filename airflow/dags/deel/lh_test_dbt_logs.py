import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.models import Variable
from airflow_utils import exe_cmd

# from dbt_utils import DBT_CONFIG
from dbt_log_parser import DBTLogParser
from slack_utils import slack_alert, slack_miss_sla, send_slack_message_api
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

    def parse_log_and_notify():
        """finds errors in models and slacks the model Owner's team"""
        dbt_home = Variable.get("dbt_home")
        manifest_file_path = f"tmp/dbt/target/lh_test/manifest.json"
        run_results_file_path = f"tmp/dbt/target/lh_test/run_results.json"

        logging.info(f"Manifest file path: {manifest_file_path}")
        logging.info(f"run_results file path: {run_results_file_path}")
        logging.info("loading data to s3...")
        s3 = S3Interface()
        s3.write(file_path=manifest_file_path, key_folder="staging")
        s3.write(file_path=run_results_file_path, key_folder="staging")

        parser = DBTLogParser(manifest_file_path, run_results_file_path, True)
        data = parser.dbt_log_parser()
        msg = """<!here> A DBT model or test owned by this team has experienced a warning or failure. <{url}|*Log*>
        ```\n{table} ```
        """
        for slack_channel in set(data["slack_id"]):
            filtered_df = data.loc[
                data["slack_id"] == slack_channel,
                ["model_owner", "path", "depends_on", "message"],
            ]
            table = filtered_df.to_markdown(tablefmt="grid", index=False)
            final_msg = msg.format(
                table=table, url=context.get("task_instance").log_url
            )
            send_slack_message_api(
                message=final_msg,
                context=context,
                channel=slack_channel,
            )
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

    # dbt_home = Variable.get("dbt_home")
    # manifest_file_path = f"{dbt_home}/target/manifest.json"
    # run_results_file_path = f"{dbt_home}/target/run_results.json"
    # returncode, output = exe_cmd(f"rm {manifest_file_path}")
    # logging.info(output)
    # returncode, output = exe_cmd(f"rm {run_results_file_path}")
    # logging.info(output)
    command = "dbt --use-experimental-parser build -s lh_dbt_logs_test \
    --profiles-dir /tmp/dbt --project-dir /tmp/dbt --target-path tmp/dbt/target/lh_test;"
    returncode, output = exe_cmd(command)
    parse_log_and_notify()
    # s3 = S3Interface()
    # s3.write(file_path="/tmp/dbt/target/lh_test/manifest.json", key_folder="staging")
    # s3.write(file_path="/tmp/dbt/target/lh_test/run_results.json", key_folder="staging")
    logging.info(returncode)
    log_output(output)
    returncode, output = exe_cmd("pwd && ls /tmp/dbt/target/lh_test")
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
