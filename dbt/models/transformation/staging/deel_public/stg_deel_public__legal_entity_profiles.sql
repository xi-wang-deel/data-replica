-- stg_deel_public__legal_entity_profiles.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_profiles',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_profiles_id,
        role_id,
        profile_id,
        legal_entity_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from {{ source('deel_public', 'legal_entity_profiles') }}
    where
        _fivetran_deleted = false
)

select *
from final
