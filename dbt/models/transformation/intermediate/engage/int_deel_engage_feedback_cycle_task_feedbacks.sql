-- int_deel_engage_feedback_cycle_task_feedbacks

{{
  config(
    materialized = 'table',
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['fctf.feedback_cycle_task_id', 'fctf.feedback_id']) }} as unique_key,
        fctf.feedback_cycle_task_id::varchar as feedback_cycle_task_id,
        fctf.feedback_id,
        feedbacks.feedback_type,
        fctf.created_at,
        fctf.updated_at
    from {{ ref('stg_deel_engage__feedback_cycle_task_feedbacks') }} as fctf
        inner join {{ ref('stg_deel_engage__feedbacks') }} as feedbacks
            on fctf.feedback_id = feedbacks.feedback_id
)

select * from final
