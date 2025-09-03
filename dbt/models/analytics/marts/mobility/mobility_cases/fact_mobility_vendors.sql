-- fact_mobility_vendors

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'vendor_id',
    tags = ['daily', 'mobility']
  )
}}


with final as (
    select * from {{ ref('int_mobility_vendors') }}
)

select * from final
