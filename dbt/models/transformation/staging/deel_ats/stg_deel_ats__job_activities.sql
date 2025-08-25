-- stg_deel_ats__job_activities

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
        id as job_activities_id,

        -- IDs
        updated_by_hris_organization_user_id,
        created_by_hris_organization_user_id,
        workflow_action_id,
        organization_id,
        job_interview_plan_id,
        activity_id,
        interview_plan_stage_id,

        -- Strings
        title,

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'job_activities') }}
    where "_meta/op" != 'd'
)

select *
from final
