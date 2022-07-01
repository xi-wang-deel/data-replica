{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

with fx_rates as (
    select
        i.invoice_id,
        i.conversion_rate as fx_rate
    from {{ ref('base_invoices') }} i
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
    hr.total / coalesce(fx_rates.fx_rate, 1) as total_usd,
    hr.invoice_report_category_id is not null as is_custom_category
from
    {{ active_snapshot('hourly_report_snapshot') }} hr
left join fx_rates on fx_rates.invoice_id = hr.invoice_id
