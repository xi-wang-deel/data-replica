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
        name as tax_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_tax_store_stream', 'taxes') }}
    where "_meta/op" != 'd'
)

select *
from final
