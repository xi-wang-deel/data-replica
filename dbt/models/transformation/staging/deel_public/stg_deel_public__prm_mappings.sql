-- stg_deel_public__prm_mappings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as prm_mappings_id,
        profile_id,

        -- Strings
        country_code,
        email,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_public', 'prm_mappings') }}
    where _fivetran_deleted = false
)

select *
from final
