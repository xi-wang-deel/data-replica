-- legalpad_visa_field_history.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['legalpad']
  )
}}

with final as (
    select *
    from {{ ref('stg_salesforce_legalpad__casehistory') }}
)

select *
from final
