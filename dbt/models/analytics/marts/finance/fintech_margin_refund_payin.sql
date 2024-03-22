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

base_refund as (
    select
        ft.item_id as invoice_id,
        ft.transaction_type,
        ft.transaction_id,
        w.payment_method,
        w.settlement_amount,
        round(w.settlement_amount / w.conversion_rate, 2) as settlement_amount_usd,
        w.withdrawal_id,
        w.withdrawal_amount_usd,
        w.transaction_amount

    from {{ ref('fact_transactions') }} as ft
        left join {{ ref('fact_withdrawals') }} as w
            on w.transaction_id::string = ft.transaction_id::string
    where
        w.purpose in ('client_refund')
),

tms_base as (
    select
        r.deel_platform_id,
        r.deel_platform_type,
        sum(iff(t.direction = 'INCOMING', t.amount, 0)) as tms_cashin,
        sum(iff(t.direction = 'INCOMING', t.usd_amount, 0)) as tms_cashin_usd,
        sum(iff(t.direction = 'OUTGOING', t.amount * -1, 0)) as tms_cashout,
        sum(iff(t.direction = 'OUTGOING', t.usd_amount * -1, 0)) as tms_cashout_usd,
        sum(iff(t.direction = 'INCOMING', t.amount, t.amount * -1)) as net_tms_cashout,
        sum(iff(t.direction = 'INCOMING', t.usd_amount, t.usd_amount * -1)) as net_tms_cashout_usd,
        sum(t.fee) as total_fees,
        array_agg(distinct t.financial_account_id)[0] as financial_account_id,
        array_agg(distinct t.financial_transaction_id)[0] as financial_transaction_id,
        array_agg(distinct r.netsuite_journal_entry_id)[0] as netsuite_journal_entry_id,
        array_agg(distinct t.provider)[0]::string as provider,
        array_agg(distinct a.name)[0]::string as name,
        array_agg(distinct a.currency_code)[0]::string as currency_code,
        array_agg(distinct t.reconciliation_id)[0] as reconciliation_id,
        count(r.reconciliation_id) as count_reconciliations,
        sum(iff(t.direction = 'INCOMING', 1, 0)) > 0 as has_incoming_transaction

    from {{ ref('fact_treasury_reconciliations') }} as r
        left join {{ ref('fact_treasury_transactions') }} as t
            on r.reconciliation_id = t.reconciliation_id
        left join {{ ref('dim_treasury_account') }} as a
            on t.financial_account_id = a.financial_account_id
    where
        r.deel_platform_type in ('Withdrawal')
    group by all
),

base_client_balance_transactions as (
    select
        item_id as invoice_id,
        sum(iff(type = 'DEPOSIT_REFUND', amount_usd, 0)) as invoice_deposit_refund_from_client_balance_usd,
        sum(iff(type = 'DEPOSIT_REFUND', amount, 0)) as invoice_deposit_refund_from_client_balance,
        sum(iff(type = 'REFUND', amount_usd, 0)) as invoice_refund_from_client_balance_usd,
        sum(iff(type = 'REFUND', amount, 0)) as invoice_refund_from_client_balance,
        sum(iff(type = 'MANUAL_ADJUSTMENT', amount_usd, 0)) as invoice_ajustment_from_client_balance_usd,
        sum(iff(type = 'MANUAL_ADJUSTMENT', amount, 0)) as invoice_ajustment_from_client_balance

    from {{ ref('client_balance_transactions') }}
    where
        type in ('DEPOSIT_REFUND', 'REFUND', 'MANUAL_ADJUSTMENT')
        and cancelled_at is null
    group by all
),

base_invoices as (
    select
        i.invoice_id,
        i.invoice_oid,
        i.client_profile_id,
        i.organization_id,
        i.payment_method,
        i.status,
        i.type,
        i.currency,
        i.payment_currency,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.deel_fee,
        i.deel_fee * (i.payment_amount_usd / i.payment_amount) as deel_fee_usd,
        i.is_parent_invoice,
        i.issued_at,
        i.paid_at,
        coalesce(bc.invoice_deposit_refund_from_client_balance_usd, 0) as deposit_refund_from_client_balance_usd,
        coalesce(bc.invoice_deposit_refund_from_client_balance, 0) as deposit_refund_from_client_balance,
        coalesce(bc.invoice_refund_from_client_balance_usd, 0) as refund_from_client_balance_usd,
        coalesce(bc.invoice_refund_from_client_balance, 0) as refund_from_client_balance,
        coalesce(bc.invoice_ajustment_from_client_balance_usd, 0) as ajustment_from_client_balance_usd,
        coalesce(bc.invoice_ajustment_from_client_balance, 0) as ajustment_from_client_balance,
        i.payment_amount
        - (deposit_refund_from_client_balance + refund_from_client_balance + ajustment_from_client_balance) as net_payment_amount,
        i.payment_amount_usd
        - (deposit_refund_from_client_balance_usd + refund_from_client_balance_usd + ajustment_from_client_balance_usd) as net_payment_amount_usd,
        bc.invoice_id is not null as is_client_balance_transaction

    from {{ ref('fact_invoices') }} as i
        left join base_client_balance_transactions as bc
            on i.invoice_id::text = bc.invoice_id::text
    where
        i.type = 'REFUND_STATEMENT'
        and i.status = 'paid'
        and i.is_parent_invoice = true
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
        rf.withdrawal_id,
        rf.transaction_id,
        -- Strings
        t.deel_platform_type,
        i.payment_method,
        i.status,
        i.type,
        i.currency,
        i.payment_currency,
        t.name,
        t.provider,
        t.currency_code as account_currency,
        rf.transaction_type,
        case
            when i.is_client_balance_transaction then 'client_balance'
            when t.deel_platform_id is not null then 'direct_refund'
        end as refund_source,
        -- Numerics
        coalesce(
            t.net_tms_cashout_usd / nullif(t.net_tms_cashout, 0),
            i.payment_amount_usd / i.payment_amount
        ) as tms_fx_rate,
        rf.settlement_amount,
        rf.settlement_amount_usd,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.deel_fee,
        i.deel_fee_usd,
        r.fx_payin_spread,
        r.fx_payin_spread_usd,
        r.fintech_revenue,
        r.fintech_revenue_usd,
        round((i.payment_amount - i.amount - i.deel_fee - coalesce(r.fintech_revenue, 0)), 2) as fintech_revenue_reconciliation,
        round((i.payment_amount_usd - i.amount_usd - i.deel_fee_usd - coalesce(r.fintech_revenue_usd, 0)), 2)
            as fintech_revenue_reconciliation_usd,
        i.deposit_refund_from_client_balance_usd,
        i.deposit_refund_from_client_balance,
        i.refund_from_client_balance_usd,
        i.refund_from_client_balance,
        i.ajustment_from_client_balance_usd,
        i.ajustment_from_client_balance,
        i.net_payment_amount,
        i.net_payment_amount_usd,
        t.total_fees,
        t.total_fees * tms_fx_rate as total_fees_usd,
        t.tms_cashin,
        t.tms_cashin_usd,
        t.tms_cashout,
        t.tms_cashout_usd,
        t.net_tms_cashout,
        t.net_tms_cashout_usd,
        coalesce(r.fintech_revenue, 0) - coalesce(t.total_fees, 0) as fintech_margin,
        coalesce(r.fintech_revenue_usd, 0)
        - coalesce(t.total_fees, 0) * tms_fx_rate as fintech_margin_usd,
        round(i.net_payment_amount_usd - coalesce(t.net_tms_cashout, 0) - coalesce(t.total_fees, 0), 2) as fintech_cost_reconciliation,
        round(fintech_cost_reconciliation * tms_fx_rate) as fintech_cost_reconciliation_usd,

        -- Booleans
        i.is_parent_invoice,
        iff(t.financial_account_id is not null, true, false) as is_paired_tms_transaction,
        iff(t.currency_code = i.payment_currency, true, false) as is_currency_consistent,
        abs(i.payment_amount_usd + rf.settlement_amount_usd - total_fees_usd) < 1 as is_amount_consistent,
        t.has_incoming_transaction,

        -- Dates
        i.issued_at,
        i.paid_at

        -- Timestamps

        -- Semi-structured data
    from
        base_invoices as i
        left join base_refund as rf
            on
                rf.invoice_id::text = i.invoice_id::text
                and rf.transaction_type = 'pay_out'
        left join tms_base as t
            on rf.withdrawal_id = t.deel_platform_id
        left join payin_revenues as r
            on i.invoice_id = r.parent_invoice_id
)

select *
from final
