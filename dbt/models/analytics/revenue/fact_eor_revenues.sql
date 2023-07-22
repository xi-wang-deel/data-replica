{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"],
) }}

with max_date_by_currency as (
    select
        to_currency,
        max(conversion_date) as max_created_at_fx
    from {{ ref('int_forex') }}
    group by 1
),

max_conversion_date as (
    select
        fxt.conversion_date,
        fxt.from_currency,
        fxt.to_currency,
        fxt.fx_rate
    from {{ ref('int_forex') }} fxt
    -- keep only max date per currency
    join max_date_by_currency mdbc
        on fxt.to_currency = mdbc.to_currency
        and fxt.conversion_date = mdbc.max_created_at_fx
),

rev_eor_revenues as ( -- only import revenue records for eor where related to management fee
    select *
    from {{ ref('rev_eor_revenues') }}
)

select
    r.report_id,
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
    r.has_management_line_item,
    r.has_local_collection_line_item,
    r.management_fee,
    r.management_fee_usd,
    r.local_collection_fee,
    r.local_collection_fee_usd,
    r.eor_management_commission,
    r.adjustments,
    r.adjustments_usd,
    r.fx_rate,
    r.amount as revenue_amount,
    r.amount_usd as revenue_amount_usd,
    fxt.conversion_date as latest_fx_date,
    iff(r.contract_currency in ('USD', 'USDC'), 1, coalesce(r.fx_rate, fxt.fx_rate)) as latest_fx_rate,
    coalesce(r.amount_usd, r.amount / latest_fx_rate) as revenue_amount_usd_latest_rate,
    -- mobility revenues
    r.expense_fees,
    r.expense_fees_usd,
    r.documentation_fee,
    r.documentation_fee_usd,
    r.mobility_management_fee,
    r.mobility_management_fee_usd,
    r.immigration_fees,
    r.immigration_fees_usd,
    r.immigration_fees_split,
    r.immigration_fees_usd_split,
    r.mobility_revenue,
    r.mobility_revenue_usd
from
    rev_eor_revenues r
    left join max_conversion_date fxt
        on r.contract_currency = fxt.to_currency
