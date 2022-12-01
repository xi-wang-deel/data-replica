--stg_legalpad_salesforce__case.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select * from {{ source('salesforce_lp', 'case') }}
    )
select
    *
from
    source