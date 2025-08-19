-- stg_deel_hr_suite__learning_program_resources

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
        id as learning_program_resources_id,
        -- IDs
        resourceable_id,
        draft_for_id,
        created_by_hris_organization_user_id,
        learning_program_id,

        -- Strings
        due_date_interval_unit,
        resourceable_type_slug,

        -- Numerics
        unlocks_days_after_previous_resource,
        position,
        due_date_interval_value,

        -- Booleans
        is_completion_required,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'learning_program_resources') }}
    where "_meta/op" != 'd'
)

select *
from final
