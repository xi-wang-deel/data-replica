import datetime
import logging
from airflow import DAG
from airflow.operators.python import PythonOperator
from slack_utils import slack_alert, send_slack_message_api
from snowflake_utils import snowflake_connection

default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2023, 6, 19),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": datetime.timedelta(minutes=5),
}

SLACK_CHANNEL_ID = "C05DUU3EBG8"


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
                org.name org_name,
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
            where (p.id is null or (p.id is not null and u.user_id is null))
            and e.gp_contract_id is not null and g2n.data['Net Pay'] is not null
            and org.name not like '%Change.org%'
            and org.name not like '%Coinbase%'
            and org.name not like '%Deel EOR%'
            and org.name not like '%MCD Global Franchising Limited%'
            order by legal_entity_name
            )
            select coalesce(org_name, 'TOTAL_ROWS') as name, count(1) cnts
            from g2n_with_no_user
            GROUP BY CUBE (org_name)
            ORDER BY 2 desc
            limit 11
    """

    g2n_with_no_bank_details = """
    with g2n_with_no_bank_details
    as (
            SELECT
            contract_oid,
            employee_number,
            first_name,
            last_name,
            name,
            legal_entity_name,
            country_code,
            payment_method,
            net_pay,
            employee_start_date,
            cycle_start_date
        FROM (
            SELECT
                e.contract_oid,
                e.employee_number,
                emp.first_name,
                emp.last_name,
                org.name,
                le.legal_entity_name,
                le.country_code,
                le.payment_method,
                g2nitem.data['Net Pay'] net_pay,
                et.start_date employee_start_date,
                pe2."START" AS cycle_start_date,
                pe2."END" AS cycle_end_date,
                ROW_NUMBER() OVER (PARTITION BY e.contract_oid ORDER BY pe2."START" DESC) AS row_num
            FROM
                raw.deel_employment.employments e
            JOIN raw.deel_public.g2n_report_items g2nitem ON g2nitem.contract_id = e.gp_contract_id
            JOIN raw.deel_employment.employees emp ON e.employee_id = emp.id
            JOIN raw.deel_employment.employment_terms et ON et.employment_id = e.id AND et.status = 'ACTIVE'
            JOIN analytics.dbt_postgres_rds.dim_legal_entity le ON le.legal_entity_id = e.payroll_legal_entity_id
            JOIN analytics.dbt_postgres_rds.dim_organization org ON le.organization_id = org.organization_id
            LEFT JOIN raw.deel_payments.method pm ON pm.client_ref = emp.id AND pm.client_type = 'GP_V1'
            JOIN RAW.DEEL_PUBLIC.g2n_report g2n ON g2n.id = g2nitem.g2n_report_id
            JOIN raw.deel_employment.payroll_events pe2 ON g2n.payroll_event_external_id = pe2.id
            WHERE
                pm.id IS NULL
                AND g2nitem.data['Net Pay'] > 0
                AND le.payment_method = 'DEEL'
                AND DATE_TRUNC('MONTH', pe2."START") = DATE_TRUNC('MONTH', CURRENT_DATE)
                and et.start_date <= pe2."END"
                and org.name not like '%Change.org%'
                and org.name not like '%Coinbase%'
        ) sub
        WHERE
    row_num = 1
    )
    select coalesce(name, 'TOTAL_ROWS') as name, count(1) cnts
    from g2n_with_no_bank_details
    GROUP BY CUBE (name)
    ORDER BY 2 desc
    limit 11
    """

    g2n_in_onboarding_status = """
     with g2n_in_onboarding_status
        as (
            SELECT *
            FROM (
                SELECT
                    e.contract_oid,
                    e.employee_number,
                    e.email AS work_email,
                    emp.first_name,
                    emp.last_name,
                    org.name,
                    le.legal_entity_name,
                    le.country_code,
                    pe."START",
                    pe."END" ,
                    g2n.payroll_event_external_id,
                    g2n.id,
                    et.start_date AS employee_start_date,
                    pe2."START" AS g2n_event_start,
                    pe2."END" AS g2n_event_end,
                    ROW_NUMBER() OVER (PARTITION BY e.contract_oid ORDER BY pe."START" DESC) AS row_num
                FROM raw.deel_employment.employments e
                JOIN RAW.DEEL_PUBLIC.contract c ON e.gp_contract_id = c.id
                JOIN raw.deel_employment.employees emp ON e.employee_id = emp.id
                JOIN raw.deel_employment.employment_terms et ON et.employment_id = e.id AND et.status = 'ACTIVE'
                JOIN analytics.dbt_postgres_rds.dim_legal_entity le ON le.legal_entity_id = e.payroll_legal_entity_id
                JOIN raw.deel_public.g2n_report_items g2nitem ON g2nitem.contract_id = e.gp_contract_id
                JOIN RAW.DEEL_PUBLIC.g2n_report g2n ON g2n.id = g2nitem.g2n_report_id
                JOIN raw.deel_employment.payroll_events pe2 ON g2n.payroll_event_external_id = pe2.id
                JOIN analytics.dbt_postgres_rds.dim_organization org ON le.organization_id = org.organization_id
                LEFT JOIN raw.deel_employment.employment_payroll_events epe ON epe.employment_id = e.id
                LEFT JOIN raw.deel_employment.payroll_events pe ON epe.payroll_event_id = pe.id
                WHERE c.status = 'onboarding'
                and org.name not like '%Change.org%'
                and org.name not like '%Coinbase%'
                and org.name not like '%Deel EOR%' -- test entity----
                and org.name not like '%MCD Global Franchising Limited%'   -- test entity ----
                    AND e.gp_contract_id IS NOT NULL
            ) sub
            WHERE row_num = 1
         )
         select coalesce(name, 'TOTAL_ROWS') as name, count(1) cnts
            from g2n_in_onboarding_status
            GROUP BY CUBE (name)
            ORDER BY 2 desc
            limit 11
    """

    duplicate_gp_profiles = """
        with duplicate_gp_profiles
        as (
            select
                org.name as org_name,
                c.contract_oid,
                c.contract_type,
                org2.name as org_name2,
                cd.contract_oid,
                cd.contract_type,
                e.employee_number,
                e.email as work_email,
                emp.first_name,
                emp.last_name,
                e2.employee_number,
                e2.email as work_email,
                emp2.first_name,
                emp2.last_name,
                le.country_code,
                fdp.*
            from
                ANALYTICS.DBT_MACHINE_LEARNING.FINCRIME_DUPLICATE_PROFILES fdp
                left join analytics.dbt_postgres_rds.fact_contracts c
                    on fdp.profile_id = c.contractor_profile_id
                left join analytics.dbt_postgres_rds.fact_contracts cd
                    on fdp.duplicate_id = cd.contractor_profile_id
                left join raw.deel_employment.employments e on e.gp_contract_id= c.contract_id
                left join raw.deel_employment.employees emp on e.employee_id=emp.id
                left join raw.deel_employment.employments e2 on e2.gp_contract_id= cd.contract_id
                left join raw.deel_employment.employees emp2 on e2.employee_id=emp2.id
                left JOIN raw.deel_employment.employment_terms et ON et.employment_id = e.id AND et.status = 'ACTIVE'
                left join analytics.dbt_postgres_rds.dim_legal_entity le
                    on le.legal_entity_id = e.payroll_legal_entity_id
                left join analytics.dbt_postgres_rds.dim_organization org on le.organization_id = org.organization_id
                left join analytics.dbt_postgres_rds.dim_legal_entity le2
                    on le2.legal_entity_id = e2.payroll_legal_entity_id
                left join analytics.dbt_postgres_rds.dim_organization org2 on le2.organization_id = org2.organization_id
            where 1=1
                and emp.first_name is not null
                and emp2.first_name is not null
                and ((c.contract_type = 'global_payroll' and cd.contract_type is not null)
                    or (cd.contract_type = 'global_payroll' and c.contract_type is not null)
                    or (c.contract_type = 'global_payroll' and cd.contract_type = 'global_payroll')
                )
                and (criteria['fullname']::float >= 0.95
                    or (criteria['user_ip']::float = 1 and criteria['fullname']::float > 0.86)
                    or (criteria['user_ip']::float = 1 and similarity_percentage > 0.5)
                    or criteria['phone_number']::float = 1
                    or criteria['email_username']::float >= 0.95
                    or criteria['pers_id_number']::float = 1
                    or criteria['withdraw_iban']::float = 1
                    or criteria['withdraw_account_number']::float = 1
                    or criteria['withdraw_email']::float = 1)
        )
         select coalesce(org_name, 'TOTAL_ROWS') as name, count(1) cnts
            from duplicate_gp_profiles
            GROUP BY CUBE (org_name)
            ORDER BY 2 desc
            limit 11
    """
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        g2n_with_no_user_res = cursor.execute(g2n_with_no_user).fetchall()
        g2n_with_no_bank_details_res = cursor.execute(
            g2n_with_no_bank_details
        ).fetchall()
        g2n_in_onboarding_status_res = cursor.execute(
            g2n_in_onboarding_status
        ).fetchall()
        duplicate_gp_profiles_res = cursor.execute(duplicate_gp_profiles).fetchall()

    process_results(
        g2n_with_no_user_res,
        "G2N - With no user",
        "https://app.snowflake.com/eu-west-1/dd28057/w2btyYH7kTco#query",
        context,
    )
    process_results(
        g2n_with_no_bank_details_res,
        "G2N - With no bank details",
        "https://app.snowflake.com/eu-west-1/dd28057/w56y6RFEYCoI#query",
        context,
    )
    process_results(
        g2n_in_onboarding_status_res,
        "People on G2N in Status Onboarding",
        "https://app.snowflake.com/eu-west-1/dd28057/w42Phli07g26#query",
        context,
    )
    process_results(
        duplicate_gp_profiles_res,
        "Duplicate GP Profiles",
        "https://app.snowflake.com/iawnckz/fk65371/w2Kos4eoptNl#query",
        context,
    )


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
