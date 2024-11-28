-- stg_deel_hr_suite__assignments

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    unique_key = 'assignment_id',
    tags = ['daily', 'deel_hr_suite', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as assignment_id,
        assignable_id,
        assignment_schedule_id,
        organization_id,
        assignee_hris_organization_user_id,
        assigned_by_hris_organization_user_id,

        -- Strings
        lower(assignable_type) as assignable_type,

        -- Booleans
        is_self_assignment,

        -- Timestamps
        due_at,
        expires_at,
        deactivated_at,
        assigned_at,
        created_at,
        updated_at,
        _fivetran_synced,

    from {{ source('deel_hr_suite', 'assignments') }}
    where
        _fivetran_deleted = false
)

select *
from final
