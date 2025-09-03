-- fact_mobility_vendor_cases

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'vendor_case_id',
    tags = ['daily', 'mobility']
  )
}}


with final as (
    select * from {{ ref('int_mobility_vendor_cases') }}
)

select * from final
