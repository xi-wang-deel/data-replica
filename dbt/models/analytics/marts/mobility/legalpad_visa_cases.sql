-- legalpad_visa_cases.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'sf_case_id',
    tags = ['legalpad']
  )
}}

with cases as (
    select *
    from {{ ref("int_salesforce_legalpad_cases") }}
)

select *
from cases