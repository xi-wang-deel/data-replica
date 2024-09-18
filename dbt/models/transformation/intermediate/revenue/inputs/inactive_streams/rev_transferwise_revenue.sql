-- rev_transferwise_revenue.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['do_not_run']
) }}
-- do_not_run tag in order to stop refreshing the model (last revenue on April'22), but still using it in fact_revenues_base

-- 31
with versions as ( -- noqa: disable=L039,L042,L048
    select a.* from (
        values
        ('transferwise', '2019-01-01', '2020-06-01'),
        ('transferwise20200601', '2020-06-01', '2020-10-01'),
        ('transferwise20201001', '2020-10-01', '2021-04-28')
    ) as a (version_name, start_date, end_date)
),

wise as (
    select 
        tr.transaction_id, 
        tr.created_at, 
        tr.profile_id, 
        tr.invoice_id,
        tr.invoice_oid,
        tr.team_id,
        w.paid_at, 
        tr.currency, 
        w.revenue, 
        w.payload,
        v.version_name,
        abs(tr.amount) as amount
    from 
        {{ ref('int_transactions') }} as tr
        inner join versions as v
            on
                tr.created_at >= v.start_date
                and tr.created_at < v.end_date
        left join {{ ref('stg_deel_public__withdrawal') }} as w
            on tr.transaction_id = w.transaction_id
    where 
        tr.transaction_type = 'pay_out'
        and w.status = 'paid'
        and w.payment_method = 'bank_transfer'
        and w.payload['transferwise'] is not null
        and tr.currency != w.payload['currency']::varchar
),

final as (
    select
        transaction_id,
        created_at,
        profile_id,
        invoice_id,
        invoice_oid,
        team_id,
        coalesce(paid_at, created_at) as paid_at,
        currency,
        revenue,
        payload,
        version_name as version,
        amount,
        payload['currency'] as withdrawal_currency,
        case
            when version_name like 'transferwise20201001' and revenue is not null then 0
            when version_name like 'transferwise2020%'
                then
                    case
                        when currency = 'USD' and (payload['currency'] = 'GBP' or payload['currency'] = 'EUR')
                            then coalesce(amount * 0.0065, 0) + 1.5 + floor(coalesce(amount, 0) / 500) * 1.5
                        else floor(coalesce(amount, 0) / 500) * 1.5 + 1.5
                    end
            when version_name = 'transferwise' then
                case
                    when currency = 'USD' and (payload['currency'] = 'GBP' or payload['currency'] = 'EUR')
                        then coalesce(amount * 0.0065, 0) + floor(coalesce(amount, 0) / 500) * 1 + 1
                    else floor(coalesce(amount, 0) / 500) * 1 + 1
                end
        end as amount_usd
    from wise
)

select *
from final
