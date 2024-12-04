-- stg_deel_hr_suite__survey_submissions

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    unique_key = 'submission_id',
    tags = ['daily', 'deel_hr_suite', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as submission_id,
        survey_id,
        assignment_id,

        -- Strings
        submitted_by_hris_organization_user_id,

        -- Dates
        submitted_at::date as submitted_date,
        created_at::date as created_date,
        updated_at::date as updated_date,
        _fivetran_synced

    from {{ source('deel_hr_suite', 'survey_submissions') }}
    where
        _fivetran_deleted = false
)

select *
from final

