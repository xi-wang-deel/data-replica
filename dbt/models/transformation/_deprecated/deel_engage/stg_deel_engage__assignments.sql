-- stg_deel_engage__assignments

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'assignment_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as assignment_id,
        assignable_id,
        company_user_id,
        cohort_id,
        assigned_by_company_user_id,
        created_by_repetition_schedule_id,
        assignment_schedule_id,

        -- Strings
        assignable_type,
        repeat_due_date_reminder_unit_slug,

        -- Numerics
        repeat_due_date_reminder_in_unit,
        created_by_assignment_automation_id,

        -- Booleans
        is_self_assignment,
        should_send_due_date_reminder,

        -- Dates

        -- Timestamps
        deactivated_at,
        due_at,
        created_at,
        updated_at,
        expires_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('zavvy_public', 'assignments') }}
    where
        _fivetran_deleted = false
)

select *
from final
