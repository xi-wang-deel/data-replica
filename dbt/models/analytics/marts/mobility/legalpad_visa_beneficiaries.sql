-- legalpad_visa_beneficiaries.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'beneficiary_id',
    tags = ['legalpad']
  )
}}

with beneficiaries as (
    select *
    from {{ ref("int_salesforce_legalpad_beneficiaries") }}
)

select *
from beneficiaries
where beneficiary_id is not null