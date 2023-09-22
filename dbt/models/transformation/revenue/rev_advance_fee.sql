-- rev_advance_fee.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

with final as (
    select
        tr.transaction_id,
        tr.created_at,
        tr.invoice_id,
        tr.profile_id,
        tr.team_id,
        a.advance_id,
        a.approved_at as paid_at,
        tr.currency,
        abs(a.advance_amount) as advance_amount,
        a.discount_rate,
        abs(a.discount_amount) as amount_usd
    from
        {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ ref('stg_deel_public__advances') }} a
            on a.advance_id = tr.advance_id
    where
        tr.contract_id = -210
        and tr.transaction_type = 'pay_in'
        and (a.advance_amount != 0 or a.discount_amount != 0)
)

select *
from final
