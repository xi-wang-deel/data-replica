-- stg_deel_ats__application_activities

{{
  config(
    materialized = 'view',
    schema = 'deel_ats',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as application_activities_id,

        -- IDs
        activity_id,
        activity_source_id,
        application_id,
        application_interview_plan_stage_id,
        organization_id,

        -- Strings
        activity_source_type_slug,
        title,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'application_activities') }}
    where "_meta/op" != 'd'
)

select *
from final
