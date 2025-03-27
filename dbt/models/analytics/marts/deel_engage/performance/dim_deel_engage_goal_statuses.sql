-- dim_deel_engage_goal_statuses

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage']
  )
}}

with goal_statuses_dedupe as ( -- dedupe goal statuses
    select
        goal_status_goals.goal_id,
        goal_statuses.slug as goal_status,
        goal_statuses.created_at as status_created_at
    from {{ ref('stg_deel_hr_suite__goal_status_goals') }} as goal_status_goals
        inner join {{ ref('stg_deel_hr_suite__goal_statuses') }} as goal_statuses
            on goal_status_goals.goal_status_id = goal_statuses.goals_status_id
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['goal_id', 'status_created_at']) }} as unique_key,
        goal_id,
        goal_status,
        status_created_at
    from goal_statuses_dedupe
)

select * from final
