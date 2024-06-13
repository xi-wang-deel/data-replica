-- fact_region_monthly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}

with final as (
    select * from {{ ref('int_gtm_region_monthly') }}
)

select *
from final
