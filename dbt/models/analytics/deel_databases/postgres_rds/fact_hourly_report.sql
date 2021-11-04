{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

with on_payroll as (
    select
        ephr.hourly_report_id
    from 
        {{ active_snapshot('eor_payroll_hourly_report_snapshot') }} ephr
        left join {{ active_snapshot('eor_payrolls_snapshot') }} epay
            on epay.payroll_id = ephr.payroll_id
    where epay.payroll_id is not null
)

select
    hr.hourly_report_id,
    hr.contract_id,
    hr.invoice_id,
    hr.reporter_profile_id,
    hr.reviewer_profile_id,
    hr.remover_profile_id,
    hr.deposit_id,
    hr.payment_cycle_id,
    hr.recurring_report_id,
    hr.reported_at,
    hr.is_confirmed,
    hr.description,
    hr.status,
    hr.bonus_amount,
    hr.amount,    
    hr.total,
    hr.filename,
    hr.deel_commission,
    hr.title,
    hr.review_reason,
    hr.reviewed_at,
    hr.type,
    hr.accounting_integrations_data,
    hr.created_at,
    hr.delete_reason,
    case
        when onpay.hourly_report_id is not null then true
        else false
    end as is_on_payroll
from 
    {{ active_snapshot('hourly_report_snapshot') }} hr
    left join on_payroll onpay
        on onpay.hourly_report_id = hr.hourly_report_id
