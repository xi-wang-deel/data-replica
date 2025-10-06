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
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        deleted_at::timestamp_tz as deleted_at,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'job_interview_plans') }}
    where "_meta/op" != 'd'
)

select *
from final
