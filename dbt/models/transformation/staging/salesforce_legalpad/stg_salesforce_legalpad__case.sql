-- stg_salesforce_legalpad__case.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        -- ids
        id as sf_case_id,

        -- all case fields
        *
    from {{ source('salesforce_legalpad', 'case') }}
    where _fivetran_deleted = false
    )

select *
from source
