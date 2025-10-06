-- fact_deel_engage_deel_hq_goals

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
        goal_id,
        path,
        created_by_hris_organization_user_id,
        goal_status_id,
        goal_1_title,
        goal_2_title,
        goal_3_title,
        goal_4_title,
        goal_5_title,
        goal_6_title
    from {{ ref('int_deel_engage_deel_hq_goals') }}
)

select *
from final
