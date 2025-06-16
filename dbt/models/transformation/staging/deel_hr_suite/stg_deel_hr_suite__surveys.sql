-- stg_deel_hr_suite__surveys

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    unique_key = 'survey_id',
    tags = ['daily', 'deel_hr_suite', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as survey_id,
        versioned_survey_id,
        organization_id,

        -- Strings
        title as survey_title,
        description as survey_description,
        repetition_rrule_string,
        answering_starts_rrule_string,
        submitting_deadline_rrule_string,
        type_slug,
        created_by_hris_organization_user_id,

        -- Dates
        created_at::date as created_date,
        published_at::date as published_date,

        -- Timestamps
        published_at,
        last_edit_at,
        created_at,
        updated_at,
        closed_at,
        due_at
    from {{ source('deel_hr_suite', 'surveys') }}
    where
        _fivetran_deleted = false
)

select *
from final
