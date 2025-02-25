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
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'application_activities') }}
    where _fivetran_deleted = false
)

select *
from final
