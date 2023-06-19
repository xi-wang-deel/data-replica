import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from slack_utils import slack_alert, send_slack
from snowflake_utils import snowflake_connection

default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 6, 19),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}


def execute_queries_and_notify(**context):
    logging.info(context)
    snowflake_worksheet_url = (
        "https://app.snowflake.com/eu-west-1/dd28057/w2btyYH7kTco#query"
    )
    g2n_with_no_user = """
        with g2n_with_no_user
            as
            (
            select
                distinct
                e.contract_oid,
                e.employee_number,
                e.email work_email,
                emp.first_name,
                emp.last_name,
                org.name,
                le.legal_entity_name,
                le.country_code,
                p.id is not null invite_sent,
                intg.id is not null has_external_hris_integration
            from raw.deel_employment.employments e
            join raw.deel_employment.employees emp on e.employee_id=emp.id
            join analytics.dbt_postgres_rds.dim_legal_entity le on le.legal_entity_id = e.payroll_legal_entity_id
            join raw.deel_public.g2n_report_items g2n on g2n.contract_id=e.gp_contract_id
            join analytics.dbt_postgres_rds.dim_organization org on le.organization_id = org.organization_id
            left join raw.deel_public.profile p on p.employee_external_id = emp.id and p.profile_type='direct_employee'
            left join analytics.dbt_postgres_rds.dim_user u on p.user_id = u.user_id
            left join raw.deel_hr.integrations intg on intg.organizationreference = org.organization_id
                    and intg.type in ('BAMBOOHR','HIBOB','WORKDAY')
            where (p.id is null or (p.id is not null and u.user_id is null)) and e.gp_contract_id is not null
                    and g2n.data['Net Pay'] is not null
            )
            select count(1)
            from g2n_with_no_user
    """
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        g2n_with_no_user_count = cursor.execute(g2n_with_no_user).fetchall()[0][0]

    logging.info(g2n_with_no_user_count)
    msg = ""
    if g2n_with_no_user_count > 0:
        msg += f"G2N with no user counts: {g2n_with_no_user_count}\n"
    if msg:
        msg += f"See expanded results <{snowflake_worksheet_url}|*here*>"
        send_slack(msg, context, "slack_gp-smoke-tests")
        logging.info(msg)
    logging.info(g2n_with_no_user_count)


dag = DAG(
    dag_id="smoke_test_notification",
    schedule_interval="0 * * * *",
    tags=["gp smoke tests", "notification"],
    default_args=default_args,
    description="Notifies #gp-smoke-tests",
    # sla_miss_callback=slack_miss_sla,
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
