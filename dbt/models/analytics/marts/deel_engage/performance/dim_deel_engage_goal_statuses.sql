-- dim_deel_engage_goal_statuses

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
        goal_id,
        goal_status,
        status_created_at,
        status_updated_at
    from {{ ref('int_deel_engage_goal_statuses') }}
)

select * from final
