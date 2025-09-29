-- stg_deel_engage__feedback_cycle_task_feedbacks

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'feedback_cycle_task_feedback_id',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        -- IDs
        id as feedback_cycle_task_feedback_id,
        feedback_cycle_task_id,
        feedback_id,

        -- Timestamps
        _fivetran_synced
        created_at,
        updated_at,

    from {{ source('zavvy_public', 'feedback_cycle_task_feedbacks') }}
    where
        _fivetran_deleted = false
)

select *
from final
