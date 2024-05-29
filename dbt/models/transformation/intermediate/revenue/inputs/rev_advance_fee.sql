-- rev_advance_fee.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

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
        tr.created_at,
        tr.invoice_id,
        tr.profile_id,
        tr.team_id,
        a.advance_id,
        a.approved_at as paid_at,
        tr.currency,
        abs(a.advance_amount) as advance_amount,
        a.discount_rate,
        case
        --Feb24 was introduced by product non-USD advances
        --For this, the column discount_amount will be already converted to USD no matter what the transaction currency is
            when
                tr.created_at >= '2024-02-01'
                or tr.currency = 'USD' then abs(a.discount_amount)
            else abs(a.discount_amount / c.fx_rate_from_forex)
        end as amount_usd
    from
        {{ ref('int_transactions') }} as tr
        inner join {{ ref('stg_deel_public__advances') }} as a
            on tr.advance_id = a.advance_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and a.approved_at::date = c.conversion_date
    where
        tr.contract_id = -210
        and tr.transaction_type = 'pay_in'
        and (a.advance_amount != 0 or a.discount_amount != 0)
)

select *
from final
