{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

with conversion as (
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
    p.client_ref::int as transaction_id,
    p.status,
    p.provider,
    p.provider_ref,
    p.amount,
    p.currency,
    p.fees:currency::text as to_currency,
    p.fees:exchangeRate::float as fx_rate_currency,
    c.rate as fx_rate_usd,
    p.amount / fx_rate_currency as to_currency_amount,
    p.amount / fx_rate_usd as amount_usd,
    p.settlement_amount,
    p.settlement_currency,
    p.settlement_amount / cs.rate as settlement_amount_usd,
    p.result,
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
    p.data['address']['country']::varchar as country,
    coalesce(p.data['method']['data']['legalType'],
            p.data['method']['data']['details']['legalType'],
            p.data['method']['data']['bank']['legalType'],
            p.data['legalType'],
            p.data['data']['legalType']
        )::text as legal_type,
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
