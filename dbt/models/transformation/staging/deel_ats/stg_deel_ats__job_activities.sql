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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'job_activities') }}
    where _fivetran_deleted = false
)

select *
from final
