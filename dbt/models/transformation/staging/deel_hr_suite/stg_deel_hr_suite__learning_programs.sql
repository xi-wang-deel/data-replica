-- stg_deel_hr_suite__learning_programs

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
        id as learning_program_id,

        -- IDs
        draft_for_id,
        marked_as_deleted_by_hris_organization_user_id,
        updated_by_hris_organization_user_id,
        organization_id,
        created_by_hris_organization_user_id,

        -- Strings
        title,

        -- Numerics

        -- Booleans
        is_time_based,
        is_self_enrollment_allowed,

        -- Dates

        -- Timestamps
        created_at,
        published_at,
        recently_edited_at,
        archived_at,
        marked_as_deleted_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'learning_programs') }}
    where _fivetran_deleted = false
)

select *
from final
