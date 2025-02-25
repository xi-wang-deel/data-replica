-- stg_deel_ats__application_interview_plan_stages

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
        id as application_interview_plan_stages_id,

        -- IDs
        application_id,
        interview_plan_stage_id,
        organization_id,
        created_by_hris_organization_user_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        moved_out_of_stage_at,
        updated_at,
        created_at,
        deleted_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'application_interview_plan_stages') }}
    where _fivetran_deleted = false
)

select *
from final
