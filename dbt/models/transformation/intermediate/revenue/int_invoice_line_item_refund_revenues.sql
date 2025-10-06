-- int_invoice_line_item_refund_revenues.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly']
) }}

with refunded_line_items as (
    select *
    from {{ ref('stg_deel_public__invoice_line_item') }}
    where
        deleted_at is null
        and refunded_line_item_id is not null
        and date_trunc(year, created_at) > '2024-01-01'
),

revenue_base as (
    select
        line_item_id,
        invoice_id,
        contract_id,
        revenue_stream_id,
        organization_id,
        invoice_status,
        sum(revenue_in_usd) as revenue_in_usd --summing revenues once we have line items refunds 
    from {{ ref('int_invoice_line_item_revenues_base') }}
    where revenue_stream_id not in (147, 148)
    group by all
),

--requiring specific logic due to deferrals with same line item ID over time
revenue_benefits as (
    select
        line_item_id,
        sum(case when revenue_stream_id = '147' then revenue_in_usd else 0 end)
        / sum(revenue_in_usd) as rev_147_pct,
        sum(case when revenue_stream_id = '148' then revenue_in_usd else 0 end)
        / sum(revenue_in_usd) as rev_148_pct
    from {{ ref('int_rev_benefits') }}
    group by all
),

revenue_benefits_allocations as (
    select
        rli.line_item_id,
        rli.invoice_id,
        ci.refund_for,
        ci.contract_id,
        147 as revenue_stream_id,
        ci.organization_id,
        ci.issued_at as revenue_date,
        null as sales_revenue_date,
        rli.type,
        ci.currency,
        div0null(rli.total * r.rev_147_pct, ci.conversion_rate) as revenue_in_usd,
        rli.total * r.rev_147_pct as amount_in_local_currency,
        ci.conversion_rate as fx_rate,
        ci.status
    from refunded_line_items as rli
        inner join revenue_benefits as r
            on rli.refunded_line_item_id = r.line_item_id
        left join {{ ref('int_credit_notes') }} as ci
            on rli.invoice_id = ci.invoice_id


    union all

    -- Second join for revenue stream 148
    select
        rli.line_item_id,
        rli.invoice_id,
        ci.refund_for,
        ci.contract_id,
        148 as revenue_stream_id,
        ci.organization_id,
        ci.issued_at as revenue_date,
        null as sales_revenue_date,
        rli.type,
        ci.currency,
        div0null(rli.total * r.rev_148_pct, ci.conversion_rate) as revenue_in_usd,
        rli.total * r.rev_148_pct as amount_in_local_currency,
        ci.conversion_rate as fx_rate,
        ci.status
    from refunded_line_items as rli
        inner join revenue_benefits as r
            on rli.refunded_line_item_id = r.line_item_id
        left join {{ ref('int_credit_notes') }} as ci
            on rli.invoice_id = ci.invoice_id

),

normal_refunds as (
    select
        rli.line_item_id,
        rli.invoice_id,
        ci.refund_for,
        rb.contract_id,
        rb.revenue_stream_id,
        rb.organization_id,
        ci.issued_at as revenue_date,
        null as sales_revenue_date,
        rli.type,
        ci.currency,
        div0null(rli.total, ci.conversion_rate) as revenue_in_usd,
        rli.total as amount_in_local_currency,
        ci.conversion_rate as fx_rate,
        rb.invoice_status as status
    from refunded_line_items as rli
        inner join revenue_base as rb
            on rli.refunded_line_item_id = rb.line_item_id
        left join {{ ref('int_credit_notes') }} as ci
            on rli.invoice_id = ci.invoice_id
),

final as (

    select *
    from normal_refunds
    union all
    select *
    from revenue_benefits_allocations
)

select
    {{ dbt_utils.generate_surrogate_key(['line_item_id', 'invoice_id', 'revenue_stream_id']) }} as unique_key,
    *
from final
