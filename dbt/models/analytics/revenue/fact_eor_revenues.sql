{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}


select
    r.invoice_id,
    r.invoice_issued_at,
    r.invoice_amount,
    r.invoice_currency,
    r.contract_id,
    r.invoice_status,
    r.contract_currency,
    r.eor_country,
    r.eor_type,
    r.employee_legal_name,
    r.employee_email,
    r.eor_email,
    r.eor_name,
    r.management_fee,
    r.management_fee_usd,
    r.eor_management_commission,
    r.adjustments,
    r.adjustments_usd,
    r.mobility_revenue,
    r.mobility_revenue_usd,
    r.amount as revenue_amount,
    r.amount_usd as revenue_amount_usd
from
    {{ ref('rev_eor_revenues') }} r
