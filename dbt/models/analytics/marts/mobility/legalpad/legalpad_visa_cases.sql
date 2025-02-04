-- legalpad_visa_cases.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'sf_case_id',
    tags = ['legalpad']
  )
}}

with final as (
    select *
    from {{ ref('int_salesforce_legalpad_cases') }}
)

select * from final
