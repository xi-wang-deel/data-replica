-- dim_deel_engage_goals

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
        goal_id::varchar as goal_id,
        legacy_parent_goal_id,
        company_id,
        created_by_company_user_id,
        visibility_id,
        goal_type_id,
        approved_by_company_user_id,
        rejected_by_company_user_id,
        marked_as_pending_by_company_user_id,
        goal_title,
        goal_path,
        should_sub_goals_inherit_visibility,
        linked_goals,
        count_linked_goals,
        starts_at,
        due_at,
        deleted_at,
        created_at,
        updated_at,
        approved_at,
        rejected_at,
        marked_as_pending_at
    from {{ ref('stg_deel_engage__goals') }}
)

select * from final
