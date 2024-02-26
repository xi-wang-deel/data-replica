-- stg_deel_tax_store__taxes.sql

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
        id as tax_id,
        entity_rate_field_id,
        agency_id,
        tax_agency_id_field_id,
        jurisdiction_id,

        -- Strings
        tax_code,
        tax_type,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_tax_store', 'taxes') }}
    where _fivetran_deleted = false
)

select *
from final
