-- stg_deel_public__entity_tags.sql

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
        id,
        tag_id,
        profile_id,
        contract_id,
        organization_id,
        creator_id,
        legal_entity_id::string as legal_entity_id,

        -- Strings
        -- Numerics
        -- Booleans
        _fivetran_deleted,

        -- Dates
        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced,
        cast(null as timestamptz) as deleted_at

        -- Semi-structured data

    from {{ source('deel_public', 'entity_tags') }}
    where _fivetran_deleted = false
)

select *
from final
