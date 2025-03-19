-- stg_deel_hr_suite__answer_option_answers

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
        id as answer_option_answer_id,

        -- IDs
        answer_option_id,
        created_by_hris_organization_user_id,
        answer_id,
        calibration_for_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        _fivetran_synced,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'answer_option_answers') }}
    where _fivetran_deleted = false
)

select *
from final
