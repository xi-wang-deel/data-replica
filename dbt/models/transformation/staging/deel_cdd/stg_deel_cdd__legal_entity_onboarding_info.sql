-- stg_deel_cdd__legal_entity_onboarding_info

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as legal_entity_onboarding_info_id,

        -- IDs
        legal_entity_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at,

        -- Semi-structured data
        products

        -- Other

    from {{ source('deel_cdd', 'legal_entity_onboarding_info') }}
    where _fivetran_deleted = false
)

select *
from final
