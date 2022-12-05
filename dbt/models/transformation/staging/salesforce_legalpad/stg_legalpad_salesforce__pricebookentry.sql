-- stg_legalpad_salesforce__pricebookentry.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- ids
        id as pricebook_entry_id,
        pricebook_2_id,
        product_2_id,
        created_by_id,
        last_modified_by_id,

        -- strings
        name,
        product_code,

        -- numerics
        unit_price,

        -- booleans
        is_active,
        use_standard_price,
        is_archived,

        -- dates
        created_date,
        last_modified_date,
        system_modstamp
    from {{ source('salesforce_legalpad', 'pricebook_entry') }}
    where is_deleted = false
)

select *
from source
