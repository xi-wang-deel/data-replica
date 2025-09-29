-- rpt_ic_payment_flow.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['daily']
) }}

with ic_flow as (
    select
        ci.invoice_id,
        ci.contractor_tx_id,
        ci.contractor_profile_id,
        ci.created_at,
        aw.auto_withdrawal_id as auto_withdrawal_id,
        iff(aw.auto_withdrawal_id is not null, true, false) as is_auto_withdrawal
    from {{ ref('int_child_invoices') }} as ci
        left join {{ ref('int_contracts') }} as c
            on ci.contract_id = c.contract_id
        left join {{ ref('stg_deel_public__transactions') }} as t
            on ci.contractor_tx_id = t.transaction_id
        left join {{ ref('stg_deel_public__auto_withdrawals') }} as aw
            on ci.contractor_tx_id = aw.invoice_tx_id
    where
        c.contract_type_main = 'ic'
        and t.deleted_at is null
),

transactions as (
    select
        t.transaction_id,
        t.advance_id,
        t.card_transaction_id,
        t.profile_id,
        t.amount_usd,
        date_trunc(day, t.created_at) as created_at,
        t.transaction_type
    from {{ ref('fact_transactions') }} as t
    where exists (
        select 1
        from ic_flow as f
        where f.contractor_profile_id = t.profile_id
    )
),

pay_in as (
    select
        transaction_id as payin_transaction_id,
        profile_id,
        amount_usd,
        created_at as pay_in_date
    from transactions
    where transaction_type = 'pay_in'
),

pay_out as (
    select
        transaction_id as payout_transaction_id,
        advance_id as payout_advance_id,
        card_transaction_id as payout_card_id,
        profile_id,
        amount_usd,
        created_at as pay_out_date
    from transactions
    where transaction_type = 'pay_out'
),

matches as (
    select
        pi.payin_transaction_id,
        po.payout_transaction_id,
        po.payout_advance_id,
        po.payout_card_id,
        pi.profile_id,
        pi.amount_usd,
        pi.pay_in_date,
        po.pay_out_date
    from pay_in as pi
        inner join pay_out as po
            on
                pi.profile_id = po.profile_id
                and pi.amount_usd = po.amount_usd
                and po.pay_out_date between pi.pay_in_date and dateadd(day, 7, pi.pay_in_date)
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ic.invoice_id', ' ic.contractor_tx_id']) }} as unique_key,
        ic.invoice_id,
        ic.contractor_tx_id as payin_transaction_id,
        m.payout_transaction_id,
        ic.auto_withdrawal_id,
        m.payout_advance_id,
        m.payout_card_id
    from ic_flow as ic
        left join matches as m
            on ic.contractor_tx_id = m.payin_transaction_id
)

select *
from final