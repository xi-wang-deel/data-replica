-- rev_fx_advance_fee.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

-- TODO move 0.006 do a separate table with historical values
-- 12

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

final as (
    select
        tr.transaction_id,
        tr.invoice_id,
        tr.invoice_oid,
        tr.profile_id,
        tr.team_id,
        tr.created_at,
        tr.currency,
        a.advance_id,
        abs(tr.amount)::float * 0.006 as rev_amount,
        ifnull(r.currency_rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as fx_rate,
        rev_amount / fx_rate as amount_usd
    from
        {{ date_snapshot('transactions_snapshot', 'transaction_id') }} tr
        join {{ ref('stg_deel_public__repayments') }} r
            on r.repayment_id = tr.repayment_id
        join {{ ref('stg_deel_public__advances') }} a
            on a.advance_id = r.advance_id
        left join conversion c
            on tr.currency = c.to_currency
            and tr.created_at::date = c.conversion_date
    where
        tr.contract_id = -206
        and tr.transaction_type = 'pay_out'
)

select *
from final
