-- fact_worker_product_monthly.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}

with final as (
    select *
    from {{ ref('int_worker_product_monthly') }}
)

select *
from final
