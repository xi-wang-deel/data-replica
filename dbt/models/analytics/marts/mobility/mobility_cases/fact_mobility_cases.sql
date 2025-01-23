-- fact_mobility_cases

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_id',
    tags = ['hourly', 'mobility']
  )
}}


with final as (
    select * from {{ ref('int_mobility_cases') }}
)

select * from final
