import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from deel_custom_packages.utils.slack_utils import slack_alert, send_slack_file
from deel_custom_packages.utils.snowflake_utils import snowflake_connection


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 10, 16),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

SLACK_CHANNEL_NAME = "gp-missing-pricing"  # see airflow var "slack_channels"


def process_results(results):
    """Send a csv file to the channel with the results."""
    num_rows = len(results.index)
    slack_msg = (
        f"There are *{str(num_rows)}* results found with missing pricing.\n"
        f"For expanded results, see the below csv."
    )

    file_name = f"{SLACK_CHANNEL_NAME}.csv"
    results.to_csv(file_name, index=False)
    send_slack_file(
        file_path=file_name, comment=slack_msg, connections=SLACK_CHANNEL_NAME
    )


def execute_queries_and_notify(**context):
    alert_query = """
        SELECT le.id, le.name, funding_fee, off_cycle_fee_flat, off_cycle_fee_per_employee, global_rerun_fee_flat,
       reports_fee_per_hour, treasury_fee
        FROM raw.deel_public.pricing_gp pgp
                JOIN raw.deel_public.pricing_applied pa
                ON pa.pricing_id = pgp.pricing_id
                JOIN raw.deel_public.legalentities le
                ON pa.legal_entity_id = le.id
        WHERE (funding_fee IS NULL OR off_cycle_fee_per_employee IS NULL OR off_cycle_fee_flat IS NULL OR
                global_rerun_fee_flat IS NULL OR reports_fee_per_hour IS NULL OR treasury_fee IS NULL);
        """

    with snowflake_connection() as conn:
        cursor = conn.cursor()
        logging.info(alert_query)
        result = cursor.execute(alert_query).fetch_pandas_all()
        if not result.empty:
            process_results(result)


dag = DAG(
    dag_id="notify_gp_missing_price",
    schedule_interval="0 0 * * *",
    tags=["gp missing price", "notification"],
    default_args=default_args,
    description="Notifies #gp-missing-price",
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
