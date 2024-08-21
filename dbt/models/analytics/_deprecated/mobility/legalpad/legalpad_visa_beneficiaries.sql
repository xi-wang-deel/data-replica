-- legalpad_visa_beneficiaries.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'beneficiary_id',
    enabled = false,
    tags = ['legalpad']
  )
}}

with beneficiaries as (
    select *
    from {{ ref("int_salesforce_legalpad_beneficiaries") }}
)

select *
from beneficiaries
