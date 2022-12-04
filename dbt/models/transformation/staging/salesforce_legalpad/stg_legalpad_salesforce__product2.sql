-- stg_legalpad_salesforce__product2.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with source as (
    select
        -- IDs
        id as product_id,
        created_by_id,
        last_modified_by_id,
        record_type_id,

        -- Strings
        name,
        product_code,
        description,
        family,
        product_type_c,

        -- Booleans
        is_active,
        is_archived,

        -- Dates
        system_modstamp,
        last_modified_date,
        created_date
    from {{ source('salesforce_legalpad', 'product_2') }}
    where is_deleted = false
    )
select
    *
from
    source
