-- deel_hr_signup_funnel_days.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr','daily']
    )
}}

select *
from {{ ref('int_deel_hr_signup_funnel_days') }}
