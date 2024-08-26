-- stg_deel_tax_store__tax_registration_agencies.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_tax_store',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as agency_id,
        jurisdiction_id,
        address_id,

        -- Strings
        name,
        display_name,
        registration_name,
        description,
        phone_number,
        additional_phone_number,
        website,
        additional_details,

        -- Numerics

        -- Booleans
        is_collection_agency,
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_tax_store', 'tax_registration_agencies') }}
    where _fivetran_deleted = false
)

select *
from final
