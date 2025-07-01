-- stg_deel_public__cycle_task_assignments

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
        id as cycle_task_assignments_id,
        organization_id,
        legal_entity_id,
        admin_profile_id,
        template_id,
        cycle_id,

        -- Strings

        -- Booleans

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'cycle_task_assignments') }}
    where _fivetran_deleted = false
)

select *
from final
