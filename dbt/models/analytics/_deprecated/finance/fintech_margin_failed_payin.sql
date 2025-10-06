-- fintech_margin_failed_payin

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly'],
    enabled = false
) }}

with pool as (
    select
        t.financial_transaction_id,
        t.usd_amount,
        t.amount,
        t.currency,
        a.name,
        t.fee,
        t.direction,
        i.invoice_id,
        i.status,
        t.created_at,
        t.uploaded_at

    from {{ ref('int_treasury_transactions') }} as t
        left join {{ ref('int_treasury_reconciliations') }} as r
            on t.reconciliation_id = r.reconciliation_id
        left join {{ ref('int_payment_statements') }} as i
            on r.deel_platform_id = i.invoice_id
        left join {{ ref('int_treasury_account') }} as a
            on t.financial_account_id = a.financial_account_id
    where
        i.is_parent_invoice = true
        and r.deel_platform_type in ('Invoice', 'InvoicesPaymentTransaction')
        and i.status not in ('paid', 'processing')
        and r.type in ('Returned')
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['ins.financial_transaction_id', 'ins.invoice_id', 'outs.financial_transaction_id']) }} as unique_key,
        ins.financial_transaction_id as tms_transaction_id_in,
        ins.invoice_id as invoice_id,
        outs.financial_transaction_id as tms_transaction_id_out,
        -- Strings
        ins.status as invoice_status,
        ins.name as in_account,
        outs.name as out_account,
        ins.currency as currency,
        -- Numerics
        ins.amount as amount_lc,
        ins.usd_amount as amount_usd,
        ins.fee as in_fixed_fee_lc,
        outs.amount as amount_out_lc,
        outs.usd_amount as amount_out_usd,
        outs.fee as out_fixed_fee_lc,
        outs.amount - ins.amount as total_cost_lc,
        (outs.amount - ins.amount) * (outs.usd_amount / outs.amount) as total_cost_usd,
        round(((outs.amount - ins.amount) - (ins.fee + outs.fee)), 2) as cash_reconciliation_lc,
        -- Booleans
        -- Dates
        ins.created_at as payin_created_at,
        outs.created_at as payout_created_at,

        -- Timestamps
        ins.uploaded_at
    from pool as ins
        left join pool as outs
            on
                /* change join to receiver and sender */
                ins.invoice_id = outs.invoice_id
                and ins.currency = outs.currency
    where
        ins.direction = 'INCOMING'
        and outs.direction = 'OUTGOING'
)

select *
from final
