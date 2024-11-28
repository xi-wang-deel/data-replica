--outreach_calls.sql
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['daily']
) }}


select * from {{ ref('int_outreach_calls') }}
