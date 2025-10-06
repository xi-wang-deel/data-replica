-- deel_hr_hris_profiles

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly'],
    enabled = false
    )
}}

with final as (
    select *
    from
        {{ ref('int_deel_hr__hris_profiles') }}
)

select * from final
