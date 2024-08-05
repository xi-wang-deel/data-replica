-- stg_deel_public__admin_profile_entities.sql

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
        id as entity_assignment_id,
        legal_entity_id,
        admin_profile_id,
        assignment_id,

        -- Strings
        type as entity_assignment_type,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_public', 'admin_profile_entities') }}
    where _fivetran_deleted = false
)

select *
from final
