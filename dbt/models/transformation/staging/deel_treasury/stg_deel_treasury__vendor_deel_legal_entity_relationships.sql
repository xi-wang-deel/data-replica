-- stg_deel_treasury__vendor_deel_legal_entity_relationships

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as vendor_entity_relationship_id,
        netsuite_id,
        vendor_id,
        deel_legal_entity_id,
        -- Strings
        -- Numerics
        -- Booleans
        is_primary,
        -- Dates
        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_treasury', 'vendor_deel_legal_entity_relationships') }}
    where not _fivetran_deleted
)

select *
from final
