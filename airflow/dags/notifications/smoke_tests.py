import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from deel_custom_packages.utils.slack_utils import slack_alert, send_slack_message_api
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.aws_utils import S3Interface
import yaml

default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 6, 19),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

SLACK_CHANNEL_ID = "C05DUU3EBG8"  # gp-smoke-tests


def process_results(results, results_name, snowflake_link, context):
    if results:
        logging.info(f"Processing {results_name}...")
        msg = ""
        i = 1
        for company, counts in results:
            if company == "TOTAL_ROWS":
                msg += (
                    f"*{results_name} total count:* {counts}. See expanded results <{snowflake_link}|*here*>.\n"
                    f"\n```Below are the top 10 organisations:\n\n"
                )
            else:
                msg += f"{str(i)}. {company} - {counts}\n"
                i += 1
        msg += "```"
    else:
        logging.info(f"{results_name} has no rows...")
        msg = f"*{results_name} total count:* 0"
    send_slack_message_api(message=msg, context=context, channel=SLACK_CHANNEL_ID)


def execute_queries_and_notify(**context):

    s3 = S3Interface()
    alerts = yaml.safe_load(s3.read("public/alerts/gp-smoke-tests", "smoke_tests.yml"))
    logging.info(alerts)

    alert_query = """
        with qry
        as (
        {query}
        )
        select coalesce({group_col_name}, 'TOTAL_ROWS') as name, count(1) cnts
        from qry
        GROUP BY CUBE ({group_col_name})
        ORDER BY 2 desc
        limit 11
        """

    with snowflake_connection() as conn:
        cursor = conn.cursor()
        for alert in alerts["alerts"]:
            sql_clean = alert["sql"].replace(";", "")
            col_name = "name" if "org_name" not in sql_clean else "org_name"
            logging.info(col_name)
            logging.info(alert_query.format(query=sql_clean, group_col_name=col_name))
            result = cursor.execute(
                alert_query.format(query=sql_clean, group_col_name=col_name)
            ).fetchall()
            process_results(result, alert["title"], alert["snowflake_url"], context)


dag = DAG(
    dag_id="smoke_test_notification",
    schedule_interval="0 8 * * *",
    tags=["gp smoke tests", "notification"],
    default_args=default_args,
    description="Notifies #gp-smoke-tests",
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
