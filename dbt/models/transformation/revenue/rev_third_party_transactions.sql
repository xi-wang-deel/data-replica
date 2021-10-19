{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

with payoneer as (
    select 
        tr.transaction_id,
        tr.invoice_id,
        tr.created_at,
        tr.profile_id,
        tr.team_id,
        w.paid_at,
        w.revenue,
        tr.currency,
        w.payment_method,
        abs(tr.amount) as amount,
        coalesce(w.rates['rates'][tr.currency],1)::numeric(38,8) as fx_rate,
        w.rates['risks'][tr.currency]::numeric(38,8) as fx_risks,
        w.rates['risk']::numeric(38,8) as fx_risk,
        greatest(tr.dbt_valid_from, w.dbt_valid_from) as valid_from,
        {{ stop_date([{'tr':true}, {'w':false}]) }} as stop_date
    from 
        {{ ref('transactions_snapshot') }} tr
        join {{ ref('withdrawal_snapshot') }} w 
            on w.transaction_id = tr.transaction_id
            and {{ join_snapshots('w', 'tr') }}
    where 
        tr.created_at between '1970-01-01' and '2021-04-16T15:19:00Z'
        and tr.transaction_type = 'pay_out'
        and w.status = 'paid'
        and (w.payment_method in ('payoneer', 'pay_pal')
            or (w.payment_method = 'bank_transfer' and w.payload ilike '%payoneer%')
        )
)

-- 21, 22, and 27
select 
    transaction_id,
    invoice_id,
    created_at,
    profile_id,
    team_id,
    paid_at,
    revenue,
    currency,
    replace(payment_method, 'bank_transfer', 'payoneer_bank_transfer') as payment_method,
    amount,
    fx_rate,
    fx_risks,
    fx_risk,
    round(iff(revenue is not null, revenue,
        case payment_method
            when 'payoneer' then 
                greatest(amount / fx_rate * ( 1 + coalesce(fx_risks, fx_risk, 0)) * 0.01, 12)
            when 'bank_transfer' then
                amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)) * 0.022 + 3
            when 'pay_pal' then
                amount / fx_rate * (1 + coalesce(fx_risks, fx_risk, 0)) * 0.025
        end
    ), 2) as amount_usd,
    valid_from,
    stop_date
from payoneer
