{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "transform"]
)}}

with repayments as (
    select
        adv.advance_id,
        sum(abs(t.amount)) as repayment_amount
    from
        {{ active_snapshot('advances_snapshot') }} adv
        left join {{ active_snapshot('transactions_snapshot') }} t
            on t.advance_id = adv.advance_id
            and t.transaction_type = 'pay_out'
    group by 1
),

conversion as (
    select 
        fxt.conversion_date::date as fx_date, 
        fxt.from_currency, 
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
)

select 
    p.payment_id,
    p.status,
    p.provider,
    p.provider_ref,
    p.amount,
    p.currency,
    p.amount / c.rate as amount_usd,
    p.settlement_amount,
    p.settlement_currency,
    p.settlement_amount / cs.rate as settlement_amount_usd,
    p.result,
    p.client_ref,
    p.fees,
    p.data,
    coalesce(p.data['method']['data']['bic']::varchar, p.data['bic']::varchar) as beneficiary_swift,
    p.data['method']['data']['intermediary']['bic']::varchar as intermediary_swift,
    p.data['method']['data']['currency']:varchar as bank_data_currency,
    case
        when p.result['error'] is not null then 1
        else 0
    end as is_error,
    coalesce(p.result['rejection_reason_message']::varchar, 
            p.result['error']::varchar, 
            p.result['exceptions'][0]['addlInf']::varchar, 
            p.result['baiType']['description']::varchar,
            p.result['status_reason']::varchar,
            p.result['items'][0]['errors']['message']::varchar) as error_message,
    p.data['address']['country'] as country,
    p.created_at,
    p.updated_at,
    p.deleted_at -- If using active_snapshot(), these are always null
from 
    {{ active_snapshot('payment_snapshot') }} p
    left join conversion c
        on p.created_at::date = c.fx_date
        and p.currency = c.to_currency
    left join conversion cs
        on p.created_at::date = cs.fx_date
        and p.settlement_currency = cs.to_currency
