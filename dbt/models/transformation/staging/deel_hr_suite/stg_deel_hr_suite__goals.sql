-- stg_deel_hr_suite__goals

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as goal_id,

        -- IDs
        created_by_hris_organization_user_id,
        organization_id,
        rejected_by_hris_organization_user_id,
        marked_as_pending_by_hris_organization_user_id,
        approved_by_hris_organization_user_id,
        goal_status_id,

        -- Strings
        title,
        path,
        visibility_slug,
        goal_type_slug,
        richtext_description,

        -- Numerics

        -- Booleans
        should_sub_goals_inherit_visibility,
        is_progress_tracking_disabled,

        -- Dates

        -- Timestamps
        marked_as_pending_at,
        _fivetran_synced,
        rejected_at,
        created_at,
        due_at,
        updated_at,
        deleted_at,
        approved_at,
        starts_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'goals') }}
    where _fivetran_deleted = false
)

select *
from final
