--stg_legalpad_salesforce__case.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
    id as sf_case_id,
    *
    from {{ source('salesforce_legalpad', 'case') }}
    )
select
    *
from
    source