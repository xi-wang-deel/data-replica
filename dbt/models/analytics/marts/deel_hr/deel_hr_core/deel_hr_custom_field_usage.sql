-- deel_hr_custom_field_usage.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

with final as (
    select *
    from {{ ref('int_deel_hr_custom_field_usage') }}
)

select *
from final
