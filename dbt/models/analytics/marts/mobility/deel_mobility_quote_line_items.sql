-- deel_mobility_quote_line_items.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_item_id',
    tags = ['hourly']
  )
}}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

final as (
    select distinct
        qi.quote_item_id,
        qi.quote_id,
        q.invoice_id,

        qit.name,
        qit.description,
        qit.report_type,
        qi.amount as local_amount,
        qi.transaction_currency,
        abs(qi.amount) / fx.fx_rate as amount_usd,

        qi.created_at,
        qi.updated_at
    from
        {{ ref('stg_deel_mobility__quote_item') }} as qi
        left join {{ ref('stg_deel_mobility__quote_item_type') }} as qit
            on qit.quote_item_type_id = qi.quote_item_type_id
        left join {{ ref('stg_deel_mobility__quote_item_type_category') }} as qitc
            on qitc.quote_item_type_id = qit.quote_item_type_id
        left join {{ ref('stg_deel_mobility__quote') }} as q
            on q.quote_id = qi.quote_id
        left join conversion as fx
            on qi.transaction_currency = fx.to_currency
            and qi.created_at::date = fx.conversion_date
    )

select *
from final
