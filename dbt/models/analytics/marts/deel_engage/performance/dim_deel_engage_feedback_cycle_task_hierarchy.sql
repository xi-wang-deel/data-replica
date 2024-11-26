-- dim_deel_engage_feedback_cycle_task_hierarchy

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
        feedback_cycle_id,
        company_id,
        feedback_cycle_title,
        feedback_cycle_created_at,
        feedback_cycle_updated_at,
        feedback_cycle_task_id,
        company_user_id,
        feedback_cycle_task_type,
        feedback_cycle_task_created_at,
        feedback_cycle_task_updated_at,
        is_completed,
        completed_at,
        is_feedback_cycle_completed,
        feedback_cycle_completed_at
    from {{ ref('int_deel_engage_feedback_cycle_task_hierarchy') }}
)

select * from final
