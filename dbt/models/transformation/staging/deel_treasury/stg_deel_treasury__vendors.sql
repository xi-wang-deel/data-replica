-- stg_deel_treasury__vendors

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
        id as vendor_id,
        netsuite_id,
        deel_legal_entity_id,
        -- Strings
        company_name,
        legal_name,
        status,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_treasury', 'vendors') }}
    where not _fivetran_deleted
)

select *
from final
