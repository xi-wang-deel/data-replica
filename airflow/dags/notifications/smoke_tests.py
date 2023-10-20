import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from deel_custom_packages.utils.slack_utils import slack_alert, send_slack_message_api
from deel_custom_packages.utils.snowflake_utils import snowflake_connection


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 6, 19),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

SLACK_CHANNEL_ID = "C05DUU3EBG8"  # gp-smoke-tests

SMOKE_TESTS = {
    "g2n_with_no_user": "G2N - With no user",
    "g2n_with_no_bank_details": "G2N - With no bank details",
    "employees_on_g2n_in_onboarding": "People on G2N in Status Onboarding",
    "employee_onboarded_missing_bank_details": "Employee onboarded but missing bank details",
    "employees_with_duplicate_contracts": "Employee with duplicate contracts",
}
LOOKER_DASH = "https://deel.cloud.looker.com/dashboards/2545?Smoke+Test+At+Date=today"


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
    alert_query = """
        select coalesce(org_name, 'TOTAL_ROWS') as name, count(1) cnts
        from analytics.dbt_product.dim_gp_smoke_test_logs
        where date_trunc(day, smoke_test_at) = current_date and smoke_test_type = '{test_type}'
        and org_name is not null
        GROUP BY CUBE (org_name)
        ORDER BY 2 desc
        limit 11
        """

    with snowflake_connection() as conn:
        cursor = conn.cursor()
        for test_type, title in SMOKE_TESTS.items():
            logging.info(alert_query.format(test_type=test_type))
            result = cursor.execute(alert_query.format(test_type=test_type)).fetchall()
            process_results(result, title, LOOKER_DASH, context)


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
