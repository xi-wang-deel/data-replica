--stg_salesforce_legalpad__opportunity_contact_role.sql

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
        id as opportunity_contact_role_id,
        opportunity_id,
        contact_id,
        created_by_id,
        last_modified_by_id,

        -- strings
        role,

        -- booleans
        is_primary,

        -- numerics

        -- dates
        created_date,
        last_modified_date

    from {{ source('salesforce_legalpad', 'opportunity_contact_role') }}
    where is_deleted = false
)

select *
from source
