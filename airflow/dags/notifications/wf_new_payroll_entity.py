import datetime
import logging
import yaml
from airflow import DAG
from airflow.operators.python import PythonOperator
from deel_custom_packages.utils.slack_utils import slack_alert, send_slack_message_api
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.aws_utils import S3Interface


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 7, 6),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

SLACK_CHANNEL_ID = "C05FR1B6220"  # wf-new-payroll-entity


def process_results(results, results_name, context):

    logging.info(f"Processing {results_name}...")
    results_formatted = results.to_markdown(tablefmt="simple", index=False)

    msg = f"*{results_name}:*\n" f"```{results_formatted}```"
    send_slack_message_api(message=msg, context=context, channel=SLACK_CHANNEL_ID)


def execute_queries_and_notify(**context):

    s3 = S3Interface()
    alerts = yaml.safe_load(
        s3.read("public/alerts/wf-new-payroll-entity", "wf_new_payroll_entity.yml")
    )
    logging.info(alerts)

    with snowflake_connection() as conn:
        cursor = conn.cursor()
        for alert in alerts["alerts"]:
            sql_clean = alert["sql"].replace(";", "")
            result = cursor.execute(sql_clean).fetch_pandas_all()
            print(result)
            if not result.empty:
                process_results(result, alert["title"], context)


dag = DAG(
    dag_id="notify_wf_new_payroll_entity",
    schedule_interval="0 9 * * *",  # every day at 9:00 GMT
    tags=["wf-new-payroll-entity", "notification"],
    default_args=default_args,
    description="Notifies #wf-new-payroll-entity",
    max_active_runs=1,
    catchup=False,
)

notify = PythonOperator(
    dag=dag,
    task_id="notify_slack",
    provide_context=True,
    python_callable=execute_queries_and_notify,
)

notify
