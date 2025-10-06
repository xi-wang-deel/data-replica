-- stg_salesforce_legalpad__pricebook2.sql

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
        id as pricebook_id,
        created_by_id,
        last_modified_by_id,

        -- strings
        name,
        description,

        -- booleans
        is_active,
        is_archived,
        is_standard,

        -- dates
        last_modified_date,
        created_date,
        system_modstamp,
        last_viewed_date,
        last_referenced_date
    from {{ source('salesforce_legalpad', 'pricebook_2') }}
    where is_deleted = false
    )

select *
from source
