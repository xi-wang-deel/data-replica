-- fintech_margin_refund_payin

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['bi_daily']
) }}

with payin_revenues as (
    select
        parent_invoice_id,
        sum(iff(revenue_stream_id = 16, revenue_local_currency, 0)) as fx_payin_spread,
        sum(iff(revenue_stream_id = 16, revenue_usd, 0)) as fx_payin_spread_usd,
        sum(iff(revenue_category = 'Fintech invoice', revenue_local_currency, 0)) as fintech_revenue,
        sum(iff(revenue_category = 'Fintech invoice', revenue_usd, 0)) as fintech_revenue_usd
    from {{ ref('transactional_revenue') }}
    where revenue_category = 'Fintech invoice' or revenue_stream_id in (5, 29)
    group by all
),

refund as (
    select
        w.transaction_id - 2 as tx_id_adj, -- the transaction_id has a -2 offset with invoice transaction_id, this will adjust the key to enable the join
        w.payment_method,
        w.settlement_amount,
        round(w.settlement_amount / w.conversion_rate, 2) as settlement_amount_usd,
        w.withdrawal_id,
        w.withdrawal_amount_usd,
        w.transaction_amount
    from {{ ref('fact_withdrawals') }} as w
    where
        w.purpose in ('client_refund')
),

tms_base as (
    select
        r.deel_platform_id,
        r.deel_platform_type,
        t.provider,
        sum(t.amount) as total_cashin,
        sum(t.usd_amount) as total_cashin_usd,
        sum(t.fee) as total_fees,
        array_agg(distinct t.financial_account_id)[0] as financial_account_id,
        array_agg(distinct t.financial_transaction_id)[0] as financial_transaction_id,
        array_agg(distinct r.netsuite_journal_entry_id)[0] as netsuite_journal_entry_id,
        array_agg(distinct t.reconciliation_id)[0] as reconciliation_id,
        count(r.reconciliation_id) as count_reconciliations

    from {{ ref('fact_treasury_reconciliations') }} as r
        left join {{ ref('fact_treasury_transactions') }} as t
            on r.reconciliation_id = t.reconciliation_id
    where
        r.deel_platform_type = 'ClientRefund'
        and t.direction = 'OUTGOING'
    group by all
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['i.invoice_id','i.client_profile_id','i.organization_id','t.financial_account_id',
                                    't.reconciliation_id', 't.deel_platform_type']) }} as payin_refund_id,
        i.invoice_id,
        i.invoice_oid,
        i.client_profile_id,
        i.organization_id,
        t.financial_account_id,
        t.financial_transaction_id,
        t.netsuite_journal_entry_id,
        t.reconciliation_id,
        i.transaction_id,
        rf.withdrawal_id,

        -- Strings
        t.deel_platform_type,
        i.payment_method,
        i.status,
        i.type,
        i.currency,
        i.payment_currency,
        a.name,
        t.provider,
        a.currency_code as account_currency,

        -- Numerics
        t.count_reconciliations,
        rf.settlement_amount,
        rf.settlement_amount_usd,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.deel_fee,
        i.deel_fee * (i.payment_amount_usd / i.payment_amount) as deel_fee_usd,
        r.fx_payin_spread,
        r.fx_payin_spread_usd,
        r.fintech_revenue,
        r.fintech_revenue_usd,
        round((i.payment_amount - i.amount - i.deel_fee - r.fintech_revenue), 2) as fintech_revenue_reconciliation,
        round((i.payment_amount_usd - i.amount_usd - deel_fee_usd - r.fintech_revenue_usd), 2)
            as fintech_revenue_reconciliation_usd,
        t.total_fees,
        t.total_fees * (t.total_cashin_usd / t.total_cashin) as total_fees_usd,
        t.total_cashin,
        t.total_cashin_usd,
        (coalesce(r.fintech_revenue, 0) - coalesce(t.total_fees, 0)) as fintech_margin,
        (coalesce(r.fintech_revenue_usd, 0) - (coalesce(t.total_fees, 0) * (coalesce(t.total_cashin_usd / t.total_cashin, 0)))) as fintech_margin_usd,
        round(i.payment_amount + t.total_cashin - t.total_fees, 2) as fintech_cost_reconciliation,
        round(fintech_cost_reconciliation * (t.total_cashin_usd / t.total_cashin), 2) as fintech_cost_reconciliation_usd,

        -- Booleans
        i.is_parent_invoice,
        iff(t.financial_account_id is not null, true, false) as is_paired_tms_transaction,
        iff(a.currency_code = i.payment_currency, true, false) as is_currency_consistent,
        abs(i.payment_amount_usd + rf.settlement_amount_usd - total_fees_usd) < 1 as is_amount_consistent,

        -- Dates
        i.issued_at,
        i.paid_at

        -- Timestamps

        -- Semi-structured data

    from
        {{ ref('fact_invoices') }} as i
        left join refund as rf
            on i.transaction_id = rf.tx_id_adj
        left join tms_base as t
            on
                rf.withdrawal_id = t.deel_platform_id
                and t.deel_platform_type = 'ClientRefund'
        left join payin_revenues as r
            on i.invoice_id = r.parent_invoice_id
        left join {{ ref('dim_treasury_account') }} as a
            on t.financial_account_id = a.financial_account_id
    where
        i.type = 'REFUND_STATEMENT'
        and i.status = 'paid'
        and i.is_parent_invoice = true
)

select *
from final
