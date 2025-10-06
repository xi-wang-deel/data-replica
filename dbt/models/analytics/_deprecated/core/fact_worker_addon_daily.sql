-- fact_worker_addon_daily.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core'],
    enabled = false
  )
}}

with final as (
    select *
    from {{ ref('int_worker_addon_daily') }}
)

select *
from final
