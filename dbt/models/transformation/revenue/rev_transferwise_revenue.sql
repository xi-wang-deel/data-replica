{{ config(
    materialized = "view",
    schema = "revenue",
    tags = ["revenue"]
) }}

-- 31
with versions as (
    select * from (
    values
        ('transferwise',         '2019-01-01', '2020-06-01'),
        ('transferwise20200601', '2020-06-01', '2020-10-01'),
        ('transferwise20201001', '2020-10-01', '2021-04-28')
    )a (version_name, start_date, end_date)
),

wise as (
    select 
        tr.transaction_id, 
        tr.created_at, 
        tr.profile_id, 
        tr.invoice_id,
        tr.team_id,
        w.paid_at, 
        tr.currency, 
        w.revenue, 
        w.payload,
        v.version_name,
        abs(tr.amount) as amount,
        {{ dbt_greatest(['tr.dbt_valid_from', 'w.dbt_valid_from']) }} as valid_from,
        {{ stop_date([{'tr':true}, {'w':false}]) }} as stop_date
    from 
        {{ ref('transactions_snapshot') }} tr
        join versions v
            on tr.created_at >= start_date
            and tr.created_at < end_date
        left join {{ ref('withdrawal_snapshot') }} w
            on w.transaction_id = tr.transaction_id
            and {{ join_snapshots('w', 'tr') }}
    where 
        tr.transaction_type = 'pay_out'
        and w.status = 'paid'
        and w.payment_method = 'bank_transfer'
        and w.payload['transferwise'] is not null
        and tr.currency != w.payload['currency']::varchar
)

select
    transaction_id, 
    created_at, 
    profile_id,
    invoice_id,
    team_id,
    paid_at, 
    currency,
    revenue,
    payload,
    version_name as version,
    amount,
    round(case
            when version_name like 'transferwise20201001' and revenue is not null then 0
            when version_name like 'transferwise2020%' then
                case
                    when currency = 'USD' and (payload['currency'] = 'GBP' or payload['currency'] = 'EUR')
                        then ifNull(amount * 0.0065, 0) + 1.5 + floor(ifNull(amount, 0)/ 500) * 1.5
                    else floor(ifNull(amount, 0)/ 500) * 1.5 + 1.5
                end
            when version_name = 'transferwise' then
                case 
                    when currency = 'USD' and (payload['currency'] = 'GBP' or payload['currency'] = 'EUR')
                        then ifNull(amount * 0.0065, 0) + floor(ifNull(amount, 0)/ 500) * 1 + 1
                    else floor(ifNull(amount, 0)/ 500) * 1 + 1
                end
        end,
    2) as amount_usd,
    valid_from,
    stop_date
from wise
