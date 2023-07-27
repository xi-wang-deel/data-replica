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

with final as (
    select distinct
        qi.quote_item_id,
        qi.quote_id,
        q.invoice_id,

        qit.name,
        qit.description,
        qit.report_type,
        qi.amount,
        qi.transaction_currency,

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
)

select *
from final
