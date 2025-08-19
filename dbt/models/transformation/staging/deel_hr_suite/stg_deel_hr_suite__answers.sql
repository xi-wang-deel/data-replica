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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,
        calibrated_at::timestamp_tz as calibrated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'answers') }}
    where "_meta/op" != 'd'
)

select *
from final
