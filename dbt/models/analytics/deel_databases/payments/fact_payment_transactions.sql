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
    t.payment_transaction_id,
    t.provider,
    t.provider_ref,
    t.type,
    t.account,
    (t.amount * -1) as amount,
    t.currency,
    t.description,
    t.data,
    t.created_at,
    cs.rate as fixerio_rate
from
    {{ active_snapshot('payment_transactions_snapshot') }} as t
    left join conversion as cs
        on t.created_at::date = cs.fx_date
        and t.currency = cs.to_currency
