-- int_client_withdrawals_refund

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_client_balance_transactions as (
    select *
    from {{ ref('int_client_balance_transactions') }}
    where
        cancelled_at is null
        and available_at is not null
        and adjusted_type in ('WITHDRAWAL')
),

fact_payments as (
    select *
    from {{ ref('int_payments') }}
),

int_invoice_payments_allocation as (
    select distinct payments_transaction_id
    from {{ ref('int_invoice_payments_allocation') }}
),

fact_withdrawals as (
    select *
    from {{ ref('fact_withdrawals') }}
    where
        status = 'paid'
        and purpose in ('client_refund')
),

withdrawals_revenues as (
    select
        transaction_id,
        sum(iff(revenue_stream_id = 17, revenue_in_local_currency, 0)) as fx_payout_spread_revenue,
        sum(iff(revenue_stream_id = 17, revenue_in_usd, 0)) as fx_payout_spread_revenue_usd,
        sum(iff(revenue_stream_id = 23, revenue_in_local_currency, 0)) as payout_exchange_fixed_revenue,
        sum(iff(revenue_stream_id = 23, revenue_in_usd, 0)) as payout_exchange_fixed_revenue_usd,
        sum(iff(revenue_stream_id = 24, revenue_in_local_currency, 0)) as payout_exchange_variable_revenue,
        sum(iff(revenue_stream_id = 24, revenue_in_usd, 0)) as payout_exchange_variable_revenue_usd,
        sum(iff(revenue_stream_id = 25, revenue_in_local_currency, 0)) as provider_fixed_revenue,
        sum(iff(revenue_stream_id = 25, revenue_in_usd, 0)) as provider_fixed_revenue_usd,
        sum(revenue_in_local_currency) as revenue_lc,
        sum(revenue_in_usd) as revenue_usd

    from {{ ref('fact_revenues_base') }}
    where
        revenue_category = 'Fintech withdrawal'
    group by all
),

int_treasury_transactions as (
    select *
    from {{ ref('int_treasury_transactions') }}
),

int_treasury_reconciliations as (
    select *
    from {{ ref('int_treasury_reconciliations') }}
),

int_treasury_transactions_reconciliations as ( /* join tms transactions and reconciliations for withdrawals */
    select
        r.deel_platform_id as withdrawal_id,
        r.deel_platform_type,
        r.reconciliation_id,
        t.financial_transaction_id,
        t.currency,
        t.created_at,
        t.provider,

        sum(t.amount) as tms_amount,
        sum(t.usd_amount) as tms_usd_amount,
        sum(t.fee * div0(t.usd_amount, t.amount)) as tms_fee_usd

    from int_treasury_transactions as t
        left join int_treasury_reconciliations as r
            on t.reconciliation_id = r.reconciliation_id
    where
        r.is_processed = true
        and r.deel_platform_type = 'Withdrawal'
    group by all
),

final as ( /* withdrawals joined with tms and refund */
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['w.withdrawal_id' , 'itr.financial_transaction_id']) }} as unique_key,
        w.withdrawal_id,
        w.transaction_id,
        itr.reconciliation_id,
        itr.financial_transaction_id,
        -- Strings
        coalesce(w.transaction_currency, w.settlement_currency) as initial_withdrawal_currency,
        case
            when p.amount is not null then p.currency
            when p.amount is null then initial_withdrawal_currency
        end as final_withdrawal_currency,
        itr.currency as cashout_currency,
        coalesce(itr.provider, w.payment_provider) as provider,
        -- Numerics
        coalesce(w.transaction_amount, w.settlement_amount) as initial_withdrawal_amount,
        initial_withdrawal_amount * p.fx_rate_currency as initial_withdrawal_amount_usd,
        itr.tms_usd_amount as final_withdrawal_amount_usd,
        itr.tms_fee_usd,
        (cb.amount_usd + r.revenue_usd + itr.tms_fee_usd + itr.tms_usd_amount) * -1 as extra_cost_usd,
        coalesce(r.fx_payout_spread_revenue, 0) as fx_payout_spread_revenue,
        coalesce(r.fx_payout_spread_revenue_usd, 0) as fx_payout_spread_revenue_usd,
        coalesce(r.payout_exchange_fixed_revenue, 0) as payout_exchange_fixed_revenue,
        coalesce(r.payout_exchange_fixed_revenue_usd, 0) as payout_exchange_fixed_revenue_usd,
        coalesce(r.payout_exchange_variable_revenue, 0) as payout_exchange_variable_revenue,
        coalesce(r.payout_exchange_variable_revenue_usd, 0) as payout_exchange_variable_revenue_usd,
        coalesce(r.provider_fixed_revenue, 0) as provider_fixed_revenue,
        coalesce(r.provider_fixed_revenue_usd, 0) as provider_fixed_revenue_usd,
        coalesce(r.revenue_lc, 0) as revenue_lc,
        coalesce(r.revenue_usd, 0) as revenue_usd,
        abs(itr.tms_amount) - abs(w.settlement_amount) as amount_diff,
        -- Booleans
        itr.withdrawal_id is not null as is_tms_paired,
        cb.adjusted_item_id is not null as is_client_balance_paired,
        row_number() over (partition by w.withdrawal_id order by w.paid_at desc) as unique_withdrawal_filter, --many reconciliations for the same withdrawal_id
        -- Dates
        -- Timestamps
        p.created_at as payment_created_at,
        w.created_at as withdrawal_created_at,
        w.paid_at as withdrawal_paid_at,
        itr.created_at as tms_transaction_date,
        w._fivetran_synced
        -- Semi-structured data

    from fact_withdrawals as w
        left join int_treasury_transactions_reconciliations as itr
            on w.withdrawal_id = itr.withdrawal_id
        left join withdrawals_revenues as r
            on w.transaction_id = r.transaction_id
        left join fact_payments as p
            on w.transaction_id = p.transaction_id
        left join int_client_balance_transactions as cb
            on w.withdrawal_id = cb.adjusted_item_id
)

select *
from final
