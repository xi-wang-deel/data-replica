-- stg_deel_hr_suite__journeys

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
        id as journey_id,

        -- IDs
        created_by_hris_organization_user_id,
        updated_by_hris_organization_user_id,
        draft_for_id,
        organization_id,
        duplicated_from_id,
        deleted_by_hris_organization_user_id,

        -- Strings
        type_slug,
        visibility_slug,
        title,
        description,

        -- Numerics

        -- Booleans
        is_self_assignment_allowed,
        is_template,
        is_cohort_based,
        is_time_based,

        -- Dates

        -- Timestamps
        recently_edited_at::timestamp_tz as recently_edited_at,
        deleted_at::timestamp_tz as deleted_at,
        archived_at::timestamp_tz as archived_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        published_at::timestamp_tz as published_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'journeys') }}
    where "_meta/op" != 'd'
)

select *
from final
