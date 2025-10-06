-- stg_netsuite_deel__vendor

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'vendor_id',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as vendor_id,
        externalid as external_id,
        -- Strings
        email,
        firstname as first_name,
        lastname as last_name,
        lower(split_part(externalid, ':', 1)) as external_id_type,
        altname as entity_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('netsuite2', 'vendor') }}
    where
        _fivetran_deleted = false
        and date_deleted is null
)

select *
from final
