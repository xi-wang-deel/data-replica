{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}

with invoices_revenue as (
    select
        contract_id,
        date_trunc('month', invoice_issued_at) as date_month,
        sum(health_fee_usd) as health_fee_usd,
        sum(pension_fee_usd) as pension_fee_usd
    from {{ ref('fact_eor_revenue_grid') }}
    group by 1, 2
),

premium_share_revenue as (
    select
        contract_id,
        date_trunc('month', event_timestamp) as date_month,
        sum(revenue_premium_share_usd) as revenue_premium_share_usd
    from {{ ref('fact_eor_healthcare_events') }}
    where event_type in ('first_enrolment', 'ongoing_enrolment', 'change_of_enrolment')
    group by 1, 2
)

select
    ir.contract_id,
    ir.date_month,
    round(coalesce(ir.health_fee_usd, 0), 2) as health_fee_usd,
    round(coalesce(ir.pension_fee_usd, 0), 2) as pension_fee_usd,
    round(coalesce(psr.revenue_premium_share_usd, 0), 2) as revenue_premium_share_usd,
    round(coalesce(ir.health_fee_usd, 0) + coalesce(ir.pension_fee_usd, 0) + coalesce(psr.revenue_premium_share_usd, 0), 2) as total_benefits_revenue_usd
from invoices_revenue ir
left join premium_share_revenue psr on ir.contract_id = psr.contract_id and ir.date_month = psr.date_month
