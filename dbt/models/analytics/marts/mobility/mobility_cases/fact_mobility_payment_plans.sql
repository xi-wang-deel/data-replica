-- fact_mobility_payment_plans

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'payment_plan_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select * from {{ ref('int_mobility_payment_plans') }}
)

select * from final
