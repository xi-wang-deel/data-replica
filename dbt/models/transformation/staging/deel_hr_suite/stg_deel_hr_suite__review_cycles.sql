-- stg_deel_hr_suite__review_cycles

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
        id as review_cycle_id,

        -- IDs
        recent_editor_hris_organization_user_id,
        organization_id,
        created_by_hris_organization_user_id,
        versioned_review_cycle_id,
        published_by_hris_organization_user_id,
        duplicated_from_id,
        lineage_uuid,

        -- Strings
        title,
        description,

        -- Numerics
        repetition_frequency,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        published_at::timestamp_tz as published_at,
        starts_at::timestamp_tz as starts_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'review_cycles') }}
    where "_meta/op" != 'd'
)

select *
from final
