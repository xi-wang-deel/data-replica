-- dim_deel_engage_goal_cycles_milestones.sql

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
        goal_cycle_id,
        goal_cycle_title,
        milestone_id,
        milestone_name,
        milestone_start_date,
        milestone_end_date
    from {{ ref('int_deel_engage_goal_cycles_milestones') }}
)

select * from final
