-- fact_mobility_process_quotes

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'quote_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select *
    from {{ ref('int_mobility_process_quotes') }}
)

select *
from final
