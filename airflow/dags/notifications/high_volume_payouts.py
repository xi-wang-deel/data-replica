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
    "start_date": datetime.datetime(2023, 6, 19),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

SLACK_CHANNEL_ID = "C05D7EYDFNH"  # high-volume-payouts


def process_results(results, results_name, context):

    logging.info(f"Processing {results_name}...")
    #  the below is not awesome but it was the fastest way I found to get this out
    results_formated = (
        results.to_csv(index=False, header=False, sep="|", doublequote=False)
        .replace("|", ", ")
        .replace('"', "")
    )
    msg = f"*{results_name}*\n" f"```{results_formated}```"
    send_slack_message_api(message=msg, context=context, channel=SLACK_CHANNEL_ID)


def execute_queries_and_notify(**context):

    s3 = S3Interface()
    alerts = yaml.safe_load(
        s3.read("public/alerts/high-volume-payouts", "high_volume_payouts.yml")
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
    dag_id="notify_high_volume_payouts",
    schedule_interval="0 */2 * * *",  # every 2 hrs
    tags=["high_volume_payouts", "notification"],
    default_args=default_args,
    description="Notifies #high-volume-payouts",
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
