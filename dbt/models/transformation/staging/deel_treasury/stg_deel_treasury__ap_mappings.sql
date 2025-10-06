-- stg_deel_treasury__ap_mappings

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
        id as ap_mapping_id,
        deel_legal_entity_id,
        financial_account_id,
        creator_id,
        -- Strings
        currency,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data
    from
        {{ source('deel_treasury', 'ap_mappings') }}
    where not _fivetran_deleted
)

select *
from final
