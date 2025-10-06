-- stg_deel_ats__applications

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
        id as applications_id,
        -- IDs
        numeric_id,
        application_form_form_builder_form_submission_id,
        job_employment_type_id,
        archivation_reason_id,
        current_application_interview_plan_stage_id,
        created_by_hris_organization_user_id,
        organization_id,
        candidate_id,
        job_id,
        job_posting_id,

        -- Strings

        -- Numerics

        -- Booleans
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        hired_at::timestamp_tz as hired_at,
        deleted_at::timestamp_tz as deleted_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_ats_stream', 'applications') }}
    where "_meta/op" != 'd'
)

select *
from final
