-- int_fintech_deel_advances

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_contractor_balances_cumulative as (
    select distinct advance_id
    from {{ ref('int_contractor_balances_cumulative') }}
),

transaction_sums as (
    select
        t.advance_id,
        sum(r.revenue_in_usd) as total_revenue_usd
    from {{ ref('fact_revenues_base') }} as r
        left join {{ ref('int_transactions') }} as t
            on r.transaction_id = t.transaction_id
    where
        r.revenue_stream_id in (1) --advance_fee
    group by all
),

base_advances as (
    select
        advance_id,
        root_advance_id,
        contract_id,
        contractor_id,
        status,
        advance_currency,
        approval_type,
        custom_status,
        exchange_currency,
        advance_amount_lc,
        advance_amount_usd,
        discount_amount_usd,
        discount_rate,
        purchased_amount_usd,
        repayment_amount_usd,
        repayments_count,
        external_repayment_amount,
        external_repayments_count,
        internal_repayment_amount,
        internal_repayments_count,
        fx_revenue_usd,
        exchange_amount,
        exchange_rate,
        days_until_due,
        has_been_overdue,
        has_been_paid,
        created_at,
        approved_at,
        updated_at,
        settled_or_current_date,
        settled_at,
        due_date,
        withdrawn_at
    from {{ ref('int_deel_advances') }}
    where
        status in ('active', 'overdue', 'lost', 'paid') -- advances with revenue
)


select
    -- IDs
    a.advance_id,
    a.root_advance_id,
    a.contract_id,
    a.contractor_id,
    -- Strings
    a.status,
    a.approval_type,
    a.custom_status,
    a.advance_currency,
    -- Numerics
    a.advance_amount_lc,
    a.advance_amount_usd,
    a.discount_amount_usd,
    a.discount_rate,
    a.purchased_amount_usd,
    a.repayment_amount_usd,
    a.repayments_count,
    a.external_repayment_amount,
    a.external_repayments_count,
    a.internal_repayment_amount,
    a.internal_repayments_count,
    a.fx_revenue_usd,
    coalesce(ts.total_revenue_usd, 0) as total_revenue_usd,
    a.days_until_due,
    -- Booleans
    a.has_been_overdue,
    a.has_been_paid,
    cb.advance_id is not null as is_paired_contractor_balance,
    -- Dates
    a.settled_or_current_date,
    -- Timestamps
    a.created_at,
    a.approved_at,
    a.updated_at,
    a.settled_at,
    a.due_date,
    a.withdrawn_at
    -- Semi-structured data

from
    base_advances as a
    left join transaction_sums as ts
        on a.advance_id = ts.advance_id
    left join int_contractor_balances_cumulative cb
        on a.advance_id = cb.advance_id
