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
        title as goal_title,
        path as goal_path,
        should_sub_goals_inherit_visibility,
        starts_at,
        due_at,
        deleted_at,
        created_at,
        updated_at,
        approved_at,
        rejected_at,
        marked_as_pending_at
    from {{ ref('stg_deel_hr_suite__goals') }}
)

select * from final
