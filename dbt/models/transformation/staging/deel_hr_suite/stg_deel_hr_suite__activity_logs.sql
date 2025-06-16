-- stg_deel_hr_suite__activity_logs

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
        id as activity_logs_id,
        -- IDs
        subject_id,
        created_by_hris_organization_user_id,
        organization_id,

        -- Strings
        subject_type_slug,
        activity_type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at,

        -- Semi-structured data
        new_state,
        changed_fields,
        old_state

        -- Other

    from {{ source('deel_hr_suite', 'activity_logs') }}
    where _fivetran_deleted = false
)

select *
from final
