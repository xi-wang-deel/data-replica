-- fintech__margin_payin.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'payin_id',
    tags = ['hourly']
  )
}}

with payin_revenues as (
    select *
    from {{ ref('transactional_revenue') }}
),

aggregated_payin_revenue as (
     select
        parent_invoice_id,
        sum(iff(revenue_stream_id = 16, revenue_local_currency, 0)) as fx_payin_spread,
        sum(iff(revenue_stream_id = 16, revenue_usd, 0)) as fx_payin_spread_usd,
        sum(iff(revenue_stream_id = 18, revenue_local_currency, 0)) as payin_provider_fixed_revenue,
        sum(iff(revenue_stream_id = 18, revenue_usd, 0)) as payin_provider_fixed_revenue_usd,
        sum(iff(revenue_stream_id = 19, revenue_local_currency, 0)) as provider_variable_revenue,
        sum(iff(revenue_stream_id = 19, revenue_usd, 0)) as provider_variable_revenue_usd,
        sum(iff(revenue_stream_id = 20, revenue_local_currency, 0)) as payment_fees_revenue,
        sum(iff(revenue_stream_id = 20, revenue_usd, 0)) as payment_fees_revenue_usd,
        sum(iff(revenue_stream_id = 29, revenue_local_currency, 0)) as service_fees_revenue,
        sum(iff(revenue_stream_id = 29, revenue_usd, 0)) as service_fees_revenue_usd,
        sum(iff(revenue_stream_id = 5, revenue_local_currency, 0)) as shield_revenue,
        sum(iff(revenue_stream_id = 5, revenue_usd, 0)) as shield_revenue_usd,
        sum(iff(revenue_category = 'Fintech invoice', revenue_local_currency, 0)) as fintech_revenue,
        sum(iff(revenue_category = 'Fintech invoice', revenue_usd, 0)) as fintech_revenue_usd
    from payin_revenues
    where revenue_category = 'Fintech invoice' or revenue_stream_id in (5,29)
    group by 1
),

tms_base_table as (
    select
        rec.deel_platform_id,
        t.financial_account_id,
        sum(t.fee) as total_fees,
        sum(t.amount) as total_cashin,
        sum(t.usd_amount) as total_cashin_usd

    from {{ ref('fact_treasury_reconciliations') }} as rec
        left join {{ ref('fact_treasury_transactions') }} as t on t.reconciliation_id = rec.reconciliation_id
    where 1 = 1
        and t.direction = 'INCOMING'
        and rec.deel_platform_type = 'Invoice'
    group by 1,2
),

fact_invoices as (
    select *
    from {{ ref('fact_invoices') }}
),

child_invoice_total_amount as (
    select
        parent_invoice_id as invoice_id,
        sum(amount) as sum_child_invoice_amount,
        sum(amount_usd) as sum_child_invoice_amount_usd
    from
        {{ ref('fact_invoices') }}
    where
        is_parent_invoice = false
        and status in ('paid', 'refunded', 'cancelled', 'skipped', 'processing')
    group by 1
),

final as (
    select
            -- IDs
        {{ dbt_utils.surrogate_key(['i.invoice_id','i.client_profile_id','i.organization_id','t.financial_account_id']) }} as payin_id,
        i.invoice_id,
        i.client_profile_id,
        i.organization_id,
        t.financial_account_id,
        -- Strings
        i.payment_method,
        i.status,
        i.type,
        i.currency,
        i.payment_currency,
        a.name,
        a.currency_code as account_currency,
        -- Numerics
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.deel_fee,
        i.deel_fee * (i.payment_amount_usd / i.payment_amount) as deel_fee_usd,
        ci.sum_child_invoice_amount,
        ci.sum_child_invoice_amount_usd,
        r.fx_payin_spread,
        r.fx_payin_spread_usd,
        r.payin_provider_fixed_revenue,
        r.payin_provider_fixed_revenue_usd,
        r.provider_variable_revenue,
        r.provider_variable_revenue_usd,
        r.payment_fees_revenue,
        r.payment_fees_revenue_usd,
        r.shield_revenue,
        r.shield_revenue_usd,
        r.fintech_revenue,
        r.fintech_revenue_usd,
        r.service_fees_revenue,
        r.service_fees_revenue_usd,
        round((i.payment_amount - i.amount - i.deel_fee - r.fintech_revenue), 2) as fintech_revenue_reconciliation,
        round((i.payment_amount_usd - i.amount_usd - deel_fee_usd - r.fintech_revenue_usd), 2) as fintech_revenue_reconciliation_usd,
        t.total_fees,
        t.total_fees * (t.total_cashin_usd / t.total_cashin) as total_fees_usd,
        t.total_cashin,
        t.total_cashin_usd,
        (r.fintech_revenue - t.total_fees) as fintech_margin,
        (r.fintech_revenue_usd - (t.total_fees * (t.total_cashin_usd / t.total_cashin))) as fintech_margin_usd,
        (i.payment_amount - t.total_cashin - t.total_fees) as fintech_cost_reconciliation,
        -- Booleans
        iff(t.financial_account_id is not null, true, false) as is_paired_tms_transaction,
        iff(a.currency_code = i.payment_currency, true, false) as is_currency_consistent,
        -- Timestamps
        i.issued_at,
        i.paid_at,
        i.money_received_at

    from fact_invoices as i
        left join aggregated_payin_revenue as r
            on i.invoice_id = r.parent_invoice_id
        left join tms_base_table as t
            on t.deel_platform_id = i.invoice_id
        left join {{ ref('dim_treasury_account') }} as a
            on a.financial_account_id = t.financial_account_id
        left join child_invoice_total_amount as ci
            on i.invoice_id = ci.invoice_id
    where 1 = 1
        and i.is_parent_invoice = true
        and i.type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
        and i.status = 'paid'
        and i.payment_method not in ('internal', 'client_balance')
)

select *
from final
