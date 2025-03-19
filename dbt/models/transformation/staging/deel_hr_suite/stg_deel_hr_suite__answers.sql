-- stg_deel_hr_suite__answers

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as answer_id,

        -- IDs
        hris_organization_user_id,
        question_id,
        assignment_id,
        form_submission_id,
        calibrated_by_hris_organization_user_id,

        -- Strings
        rich_text_answer,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced,
        calibrated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'answers') }}
    where _fivetran_deleted = false
)

select *
from final
