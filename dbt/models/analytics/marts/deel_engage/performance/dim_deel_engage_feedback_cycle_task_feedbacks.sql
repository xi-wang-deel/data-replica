-- dim_deel_engage_feedback_cycle_task_feedbacks

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}


with final as (
    select
        unique_key,
        feedback_cycle_task_id,
        feedback_id,
        feedback_type,
        created_at,
        updated_at
    from {{ ref('int_deel_engage_feedback_cycle_task_feedbacks') }}
)

select * from final
