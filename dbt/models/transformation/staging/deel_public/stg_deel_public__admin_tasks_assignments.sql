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
        template_id

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_public', 'admin_tasks_assignments') }}
    where _fivetran_deleted = false
)

select *
from final
