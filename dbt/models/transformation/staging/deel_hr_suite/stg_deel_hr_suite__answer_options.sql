-- stg_deel_hr_suite__answer_options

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
        id as answer_option_id,

        -- IDs
        lineage_uuid,
        duplicated_from_id,
        question_id,

        -- Strings
        label,

        -- Numerics
        value,
        position,

        -- Booleans
        is_text_answer_allowed,
        is_text_answer_required,
        is_ignored_in_analytics,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'answer_options') }}
    where _fivetran_deleted = false
)

select *
from final
