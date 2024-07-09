-- dim_hris_profile_demographics.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_record_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

with final as (
    select *
    from {{ ref('int_deel_hr__hris_profile_demographics') }}
)

select *
from final
