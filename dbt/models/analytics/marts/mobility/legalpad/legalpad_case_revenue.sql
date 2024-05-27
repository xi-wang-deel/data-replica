-- legalpad_case_revenue.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_rev_surrogate_key',
    tags = ['legalpad']
  )
}}

with case_revenue as (
    select *
    from {{ ref("int_salesforce_legalpad_revenue_per_case") }}
)

select *
from case_revenue
