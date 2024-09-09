-- rev_third_party_transactions

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['do_not_run']
) }}
-- do_not_run tag in order to stop refreshing the model (last revenue on April'22), but still using it in fact_revenues_base

-- Only one record has a missing rate
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

payoneer as (
    select
        tr.transaction_id,
        tr.invoice_id,
        tr.invoice_oid,
        tr.created_at,
        tr.profile_id,
        tr.team_id,
        w.paid_at,
        w.revenue,
        tr.currency,
        w.payment_method,
        abs(tr.amount) as amount,
        coalesce(w.rates['rates'][tr.currency], 1)::numeric(38, 8) as tr_rate,
        c.fx_rate_from_forex,
        iff(tr.currency not like 'USD%' and tr_rate = 1, c.fx_rate_from_forex, tr_rate) as rate,
        w.rates['risks'][tr.currency]::numeric(38, 8) as fx_risks,
        w.rates['risk']::numeric(38, 8) as fx_risk,
        rate * (1 + coalesce(fx_risks, fx_risk, 0)) as fx_rate
    from
        {{ ref('int_transactions') }} as tr
        inner join {{ ref('stg_deel_public__withdrawal') }} as w
            on tr.transaction_id = w.transaction_id
        left join conversion as c
            on
                tr.currency = c.to_currency
                and w.paid_at::date = c.conversion_date
    where
        tr.created_at between '1970-01-01' and '2021-04-16T15:19:00Z'
        and tr.transaction_type = 'pay_out'
        and w.status = 'paid'
        and (
            w.payment_method in ('payoneer', 'pay_pal')
            or (w.payment_method = 'bank_transfer' and w.payload ilike '%payoneer%')
        )
),

final as (
    -- 21, 22, and 27
    select
        transaction_id,
        invoice_id,
        invoice_oid,
        created_at,
        profile_id,
        team_id,
        paid_at,
        revenue,
        currency,
        replace(payment_method, 'bank_transfer', 'payoneer_bank_transfer') as payment_method,
        fx_rate_from_forex,
        fx_rate,
        fx_risks,
        fx_risk,
        iff(
            revenue is not null, revenue,
            case payment_method
                when 'payoneer'
                    then
                        iff(amount / fx_rate * 0.01 > 12, amount * 0.01, 12 * fx_rate)
                when 'bank_transfer' then amount * 0.022 + 3
                when 'pay_pal' then amount * 0.025
            end
        ) as rev_amount,
        rev_amount / fx_rate as amount_usd
    from payoneer
)

select *
from final
