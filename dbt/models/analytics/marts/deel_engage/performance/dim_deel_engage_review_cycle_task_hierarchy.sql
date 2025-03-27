-- dim_deel_engage_review_cycle_task_hierarchy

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
        review_cycle_id,
        organization_id,
        review_cycle_title,
        review_cycle_created_at,
        review_cycle_updated_at,
        review_cycle_task_id,
        owner_hris_organization_user_id,
        review_cycle_task_type,
        review_cycle_task_created_at,
        review_cycle_task_updated_at,
        is_completed,
        completed_at,
        is_review_cycle_completed,
        review_cycle_completed_at
    from {{ ref('int_deel_engage_review_cycle_task_hierarchy') }}
)

select * from final
