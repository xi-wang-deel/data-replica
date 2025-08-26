-- int_billing_credits_attribution.sql

{{
  config(
    materialized = 'table',
    unique_key = 'invoice_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

-- deel billing credits (DBCs) can be used to pay for payroll
-- clients can add funds to their balance and then use it later
-- the mapping of the item id is stated here: https://letsdeel.slack.com/archives/C06MC3R17MW/p1728997610380759?thread_ts=1728989228.364399&cid=C06MC3R17MW
-- withdrawal type is not included in the mapping, so we ignore it since we don't know what it does
-- even within this mapping, there are joins to other objects

with fx as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

dbc_ps as (
    select
        'DBC' as credit_type,
        'Payment Statements' as source,
        cbt.client_balance_transaction_id as balance_transaction_id,
        cbt.organization_id,
        ps.invoice_id,
        cbt.type,
        cbt.currency,
        cbt.amount,
        cbt.amount / fx.fx_rate as amount_usd,
        ps.amount_usd as invoice_amount_usd,
        abs(ps.amount_usd) - abs(cbt.amount / fx.fx_rate) as amount_dif,
        ps.fee_credit_applied_usd,
        cbt.created_at,
        cbt.available_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_payment_statements') }} as ps
            on cbt.item_id = ps.invoice_id
        left join fx
            on
                cbt.currency = fx.to_currency
                and cbt.created_at::date = fx.conversion_date
    where
        cbt.type in ('OVERPAYMENT', 'PAYMENT')
        and ps.invoice_id is not null
),

dbc_ci as (
    select
        'DBC' as credit_type,
        'Child Invoices' as source,
        cbt.client_balance_transaction_id as balance_transaction_id,
        cbt.organization_id,
        ci.invoice_id,
        cbt.type,
        cbt.currency,
        cbt.amount,
        cbt.amount / fx.fx_rate as amount_usd,
        ci.amount_usd as invoice_amount_usd,
        abs(ci.amount_usd) - abs(cbt.amount / fx.fx_rate) as amount_dif,
        ci.fee_credit_applied_usd,
        cbt.created_at,
        cbt.available_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_child_invoices') }} as ci
            on cbt.item_id = ci.invoice_id
        left join fx
            on
                cbt.currency = fx.to_currency
                and cbt.created_at::date = fx.conversion_date
    where
        cbt.type in ('ONE_OFF_FUNDING', 'EOR_FUNDING_PAY_IN')
        and ci.invoice_id is not null
),

dbc_rs as (
    select
        'DBC' as credit_type,
        'Refund Statements' as source,
        cbt.client_balance_transaction_id as balance_transaction_id,
        cbt.organization_id,
        rs.invoice_id,
        cbt.type,
        cbt.currency,
        cbt.amount,
        cbt.amount / fx.fx_rate as amount_usd,
        rs.amount_usd as invoice_amount_usd,
        abs(rs.amount_usd) - abs(cbt.amount / fx.fx_rate) as amount_dif,
        rs.fee_credit_applied_usd,
        cbt.created_at,
        cbt.available_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_child_invoices') }} as rs
            on cbt.item_id = rs.invoice_id
        left join fx
            on
                cbt.currency = fx.to_currency
                and cbt.created_at::date = fx.conversion_date
    where
        cbt.type in ('DEPOSIT_REFUND', 'REFUND')
        and rs.invoice_id is not null
    group by all
),

-- almost no invoice ids are obtained from here
-- but the most invoices we can map, the better, and according to engineering's mapping
-- these types of balance transactions map to a transaction
dbc_ts as (
    select
        'DBC' as credit_type,
        'Transactions' as source,
        cbt.client_balance_transaction_id as balance_transaction_id,
        cbt.organization_id,
        t.invoice_id,
        cbt.type,
        cbt.currency,
        cbt.amount,
        cbt.amount / fx.fx_rate as amount_usd,
        t.amount_usd as invoice_amount_usd,
        abs(t.amount_usd) - abs(cbt.amount / fx.fx_rate) as amount_dif,
        null as fee_credit_applied_usd,
        cbt.created_at,
        cbt.available_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_transactions') }} as t
            on cbt.item_id::varchar = t.transaction_id::varchar
        left join fx
            on
                cbt.currency = fx.to_currency
                and cbt.created_at::date = fx.conversion_date
    where
        cbt.type in ('BALANCE_TRANSFER')
        and t.invoice_id is not null
),

dbc_invoices as (
    select * from dbc_ps
    union all
    select * from dbc_ci
    union all
    select * from dbc_rs
    union all
    select * from dbc_ts
),

pbc_invoices as (
    select
        'PBC' as credit_type,
        'Fee Balance Transactions' as source,
        fbt.fee_balance_transaction_id as balance_transaction_id,
        fbt.organization_id,
        fbt.invoice_id,
        fbt.type,
        null as currency,
        fbt.amount,
        fbt.amount as amount_usd, -- prepaid billing credits are already in USD
        coalesce(ci.amount_usd, ps.amount_usd) as invoice_amount_usd,
        abs(ci.amount_usd) - abs(fbt.amount) as amount_dif, -- prepaid billing credits are not used to pay for invoices
        coalesce(ci.fee_credit_applied_usd, ps.fee_credit_applied_usd) as fee_credit_applied_usd,
        fbt.created_at,
        fbt.created_at as available_at
    from {{ ref('stg_deel_public__fee_balance_transactions') }} as fbt
        left join {{ ref('int_child_invoices') }} as ci
            on fbt.invoice_id = ci.invoice_id
        left join {{ ref('int_payment_statements') }} as ps
            on fbt.invoice_id = ps.invoice_id
),

final as (
    select {{ dbt_utils.generate_surrogate_key(['source', 'balance_transaction_id']) }} as unique_key, * from dbc_invoices
    union all
    select {{ dbt_utils.generate_surrogate_key(['source', 'balance_transaction_id']) }} as unique_key, * from pbc_invoices
)

select *
from final
