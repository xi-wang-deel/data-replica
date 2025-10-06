-- int_deel_engage_review_cycle_task_feedbacks

{{
  config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['fctf.review_cycle_task_id', 'fctf.feedback_id']) }} as unique_key,
        fctf.review_cycle_task_id::varchar as review_cycle_task_id,
        fctf.feedback_id,
        feedbacks.type_slug as feedback_type,
        fctf.created_at,
        fctf.updated_at
    from {{ ref('stg_deel_hr_suite__review_cycle_task_feedbacks') }} as fctf
        inner join {{ ref('stg_deel_hr_suite__feedbacks') }} as feedbacks
            on fctf.feedback_id = feedbacks.feedback_id
)

select * from final
