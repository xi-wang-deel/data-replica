import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator
from slack_utils import slack_alert, send_slack_message_api
from snowflake_utils import snowflake_connection
from dbt_utils import DBT_CONFIG

default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 8, 8),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

SLACK_CHANNEL_ID = "C05LP08MY2E"  # risky-payment-notifications


def process_results(results, results_name, context):
    results_formatted = results.to_markdown(tablefmt="simple", index=False)
    msg = f"*{results_name}:*\n" f"```{results_formatted}```"
    send_slack_message_api(message=msg, context=context, channel=SLACK_CHANNEL_ID)


def execute_queries_and_notify(**context):
    alert_msg = (
        "These contracts / ad hoc payments have been created today, meeting the following criteria: "
        "annual salary / contract rate greater than $300k USD or ad hoc payment greater than $40k USD"
    )
    sql = """select
               'adhoc_payment' as TYPE,
               contract_id as "CONTRACT ID",
               contract_oid "CONTRACT OID",
               payment_type "PAYMENT TYPE",
               payment_status as "STATUS",
               organization_name as "ORGANIZATION",
               employment_country as "EMPLOYMENT COUNTRY",
               TO_CHAR(amount_usd, 'FM$999,999,999') as "AMOUNT",
               admin_dash_link "ADMIN DASH LINK",
               to_varchar(created_at, 'YYYY-MM-DD HH24:MI:SS') as "CREATED AT"
        from analytics.dbt_payments.rpt_large_adhoc_payments
        where inserted_at::date = current_date
        union all
        select
               'high_salary_contract' as TYPE,
               contract_id,
               contract_oid,
               CONTRACT_TYPE,
               contract_status,
               ORGANIZATION_NAME,
               employment_country,
               TO_CHAR(annual_Rate_usd, 'FM$999,999,999') as "AMOUNT",
               admin_dash_link,
               to_varchar(created_at, 'YYYY-MM-DD HH24:MI:SS') as "CREATED AT"
        from analytics.dbt_payments.rpt_high_salary_contracts
        where inserted_at::date = current_date
        order by 1,2;
        """
    logging.info(f"Running: {sql}")
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        result = cursor.execute(sql).fetch_pandas_all()
        logging.info(result.head())
        if not result.empty:
            process_results(result, alert_msg, context)


dag = DAG(
    dag_id="notify_risky_payment_notifications",
    schedule_interval="0 1 * * *",  # at 1 am
    tags=["high_volume_payouts", "notification"],
    default_args=default_args,
    description="Notifies #temp-risky-payment-notifications",
    max_active_runs=1,
    catchup=False,
)

notify = PythonOperator(
    dag=dag,
    task_id="notify_slack",
    provide_context=True,
    python_callable=execute_queries_and_notify,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser --no-write-json build -s tag:risky_payments {DBT_CONFIG}",
)

dbt_build >> notify
