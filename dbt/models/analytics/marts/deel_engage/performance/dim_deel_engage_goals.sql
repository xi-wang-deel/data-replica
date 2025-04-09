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
        goal_id,
        organization_id,
        created_by_hris_organization_user_id,
        visibility_slug,
        goal_type_slug,
        approved_by_hris_organization_user_id,
        rejected_by_hris_organization_user_id,
        marked_as_pending_by_hris_organization_user_id,
        goal_title,
        goal_path,
        should_sub_goals_inherit_visibility,
        richtext_description,
        is_progress_tracking_disabled,
        goal_status_id,
        starts_at,
        due_at,
        created_at,
        approved_at,
        rejected_at,
        goal_cycle_title,
        goal_cycle_created_at,
        goal_cycle_updated_at,
        value,
        normalized_value_percentage,
        marked_as_pending_at,
        latest_updated_at,
        latest_goal_status,
        goal_approval_status

    from {{ ref('int_deel_engage_goals') }}
)

select * from final
