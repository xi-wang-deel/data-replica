-- stg_deel_public__admin_tasks_assignments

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
        id as admin_tasks_assignments_id,
        organization_id,
        legal_entity_id,
        admin_profile_id,
        template_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        -- Semi-structured data

    from {{ source('deel_public_stream', 'admin_tasks_assignments') }}
    where "_meta/op" != 'd'
)

select *
from final
