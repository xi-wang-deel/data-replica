-- stg_deel_ats__job_interview_plans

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
        id as job_interview_plan_id,
        -- IDs
        interview_plan_id,
        organization_id,
        workflow_id,
        job_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced,
        deleted_at,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats', 'job_interview_plans') }}
    where _fivetran_deleted = false
)

select *
from final
