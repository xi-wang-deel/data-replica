-- stg_deel_hr_suite__review_cycle_task_feedbacks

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
        id as review_cycle_task_feedback_id,

        -- IDs
        feedback_id,
        review_cycle_task_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite', 'review_cycle_task_feedbacks') }}
    where _fivetran_deleted = false
)

select *
from final
