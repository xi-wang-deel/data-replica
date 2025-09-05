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

with client_balance_transactions_ps as (
    select
        ps.invoice_id,
        listagg(cbt.client_balance_transaction_id, ', ')::varchar as balance_transaction_id,
        cbt.organization_id,
        listagg(cbt.type, ', ')::varchar as type,
        cbt.currency,
        ps.conversion_rate,
        ps.fee_credit_applied_usd,
        sum(cbt.amount) as amount,
        max(ps.amount) as invoice_amount_lc,
        max(ps.amount_usd) as invoice_amount_usd,
        max(cbt.created_at) as created_at,
        max(cbt.available_at) as available_at,
        max(cbt.cancelled_at) as cancelled_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_payment_statements') }} as ps
            on cbt.item_id = ps.invoice_id
    where
        cbt.type in ('OVERPAYMENT', 'PAYMENT')
        and ps.invoice_id is not null
        and cbt.amount != 0
        and cbt.cancelled_at is null
    group by all
),

dbc_ps as (
    select
        'DBC' as credit_type,
        'Payment Statements' as source,
        balance_transaction_id::varchar as balance_transaction_id,
        organization_id,
        invoice_id,
        type,
        currency,
        amount,
        round(amount / conversion_rate, 2) as amount_usd,
        amount as invoice_amount_lc,
        amount_usd as invoice_amount_usd,
        abs(amount_usd) - abs(round(amount / conversion_rate, 2)) as amount_dif,
        fee_credit_applied_usd,
        created_at,
        available_at,
        cancelled_at
    from client_balance_transactions_ps
    where amount != 0
),

client_balance_transactions_ci as (
    select
        ci.invoice_id,
        listagg(cbt.client_balance_transaction_id, ', ')::varchar as balance_transaction_id,
        cbt.organization_id,
        listagg(cbt.type, ', ')::varchar as type,
        cbt.currency,
        ci.conversion_rate,
        ci.fee_credit_applied_usd,
        sum(cbt.amount) as amount,
        max(ci.amount) as invoice_amount_lc,
        max(ci.amount_usd) as invoice_amount_usd,
        max(cbt.created_at) as created_at,
        max(cbt.available_at) as available_at,
        max(cbt.cancelled_at) as cancelled_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_child_invoices') }} as ci
            on cbt.item_id = ci.invoice_id
    where
        cbt.type in ('ONE_OFF_FUNDING', 'EOR_FUNDING_PAY_IN')
        and ci.invoice_id is not null
        and cbt.amount != 0
        and cbt.cancelled_at is null
    group by all
),

dbc_ci as (
    select
        'DBC' as credit_type,
        'Child Invoices' as source,
        balance_transaction_id::varchar as balance_transaction_id,
        organization_id,
        invoice_id,
        type,
        currency,
        amount,
        round(amount / conversion_rate, 2) as amount_usd,
        amount as invoice_amount_lc,
        amount_usd as invoice_amount_usd,
        abs(amount_usd) - abs(round(amount / conversion_rate, 2)) as amount_dif,
        fee_credit_applied_usd,
        created_at,
        available_at,
        cancelled_at
    from client_balance_transactions_ci
    where amount != 0
),

client_balance_transactions_rs as (
    select
        rs.invoice_id,
        listagg(cbt.client_balance_transaction_id, ', ')::varchar as balance_transaction_id,
        cbt.organization_id,
        listagg(cbt.type, ', ')::varchar as type,
        cbt.currency,
        rs.conversion_rate,
        rs.fee_credit_applied_usd,
        sum(cbt.amount) as amount,
        max(rs.amount) as invoice_amount_lc,
        max(rs.amount_usd) as invoice_amount_usd,
        max(cbt.created_at) as created_at,
        max(cbt.available_at) as available_at,
        max(cbt.cancelled_at) as cancelled_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_refund_statements') }} as rs
            on cbt.item_id = rs.invoice_id
    where
        cbt.type in ('DEPOSIT_REFUND', 'REFUND')
        and rs.invoice_id is not null
        and cbt.amount != 0
        and cbt.cancelled_at is null
    group by all
),

dbc_rs as (
    select
        'DBC' as credit_type,
        'Refund Statements' as source,
        balance_transaction_id::varchar as balance_transaction_id,
        organization_id,
        invoice_id,
        type,
        currency,
        amount,
        round(amount / conversion_rate, 2) as amount_usd,
        amount as invoice_amount_lc,
        amount_usd as invoice_amount_usd,
        abs(amount_usd) - abs(round(amount / conversion_rate, 2)) as amount_dif,
        fee_credit_applied_usd,
        created_at,
        available_at,
        cancelled_at
    from client_balance_transactions_rs
    where amount != 0
),

-- almost no invoice ids are obtained from here
-- but the most invoices we can map, the better, and according to engineering's mapping
-- these types of balance transactions map to a transaction
dbc_ts as (
    select
        'DBC' as credit_type,
        'Transactions' as source,
        cbt.client_balance_transaction_id::varchar as balance_transaction_id,
        cbt.organization_id,
        t.invoice_id,
        cbt.type,
        cbt.currency,
        cbt.amount,
        round(cbt.amount / (t.amount_usd / t.amount), 2) as amount_usd,
        t.amount as invoice_amount_lc,
        t.amount_usd as invoice_amount_usd,
        abs(t.amount_usd) - abs(round(cbt.amount / (t.amount_usd / t.amount), 2)) as amount_dif,
        null as fee_credit_applied_usd,
        cbt.created_at,
        cbt.available_at,
        cbt.cancelled_at
    from {{ ref('stg_deel_public__client_balance_transactions') }} as cbt
        left join {{ ref('int_transactions') }} as t
            on cbt.item_id::varchar = t.transaction_id::varchar
    where
        cbt.type in ('BALANCE_TRANSFER')
        and t.invoice_id is not null
        and cbt.cancelled_at is null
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

-- we can have mlutiple fee balances in the same invoice, so we need to sum these
-- and get the max of the invoice amount in order to not duplicate amounts
fee_balance_transactions as (
    select
        fbt.invoice_id,
        listagg(fbt.fee_balance_transaction_id, ', ')::varchar as balance_transaction_id,
        fbt.organization_id,
        listagg(fbt.type, ', ')::varchar as type,
        coalesce(ci.conversion_rate, ps.conversion_rate) as conversion_rate,
        coalesce(ci.currency, ps.currency) as currency,
        sum(coalesce(ci.fee_credit_applied_usd, ps.fee_credit_applied_usd)) as fee_credit_applied_usd,
        sum(fbt.amount) as amount,
        max(coalesce(ci.amount, ps.amount)) as invoice_amount_lc,
        max(coalesce(ci.amount_usd, ps.amount_usd)) as invoice_amount_usd,
        max(fbt.created_at) as created_at,
        max(fbt.created_at) as available_at,
        max(fbt.canceled_at) as cancelled_at
    from {{ ref('stg_deel_public__fee_balance_transactions') }} as fbt
        left join {{ ref('int_child_invoices') }} as ci
            on fbt.invoice_id = ci.invoice_id
        left join {{ ref('int_payment_statements') }} as ps
            on fbt.invoice_id = ps.invoice_id
    where
        fbt.amount != 0
        and fbt.canceled_at is null
    group by all
),

pbc_invoices as (
    select
        'PBC' as credit_type,
        'Fee Balance Transactions' as source,
        balance_transaction_id,
        organization_id,
        invoice_id,
        type,
        currency,
        round(amount * conversion_rate, 2) as amount,
        amount as amount_usd, -- prepaid billing credits are already in USD
        invoice_amount_lc,
        invoice_amount_usd,
        invoice_amount_usd - round(amount * conversion_rate, 2) as amount_dif,
        fee_credit_applied_usd,
        created_at,
        available_at,
        cancelled_at
    from fee_balance_transactions
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['source', 'invoice_id']) }} as unique_key,
        *
    from dbc_invoices
    union all
    select
        {{ dbt_utils.generate_surrogate_key(['source', 'invoice_id']) }} as unique_key,
        *
    from pbc_invoices
)

select *
from final
-- we are manually excluding invoices where the source data is a bit weird
-- and there are rows with the same invoice pointing to different organizations
where invoice_id not in ('11887511', '14777454')
-- and we will qualify the rest of cases where we have transactions in more than one currency for the same invoice
qualify row_number() over (partition by invoice_id order by currency desc) = 1
