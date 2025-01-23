-- fact_mobility_process_quote_items

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_item_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select * from {{ ref('int_mobility_process_quote_items') }}
)

select * from final
