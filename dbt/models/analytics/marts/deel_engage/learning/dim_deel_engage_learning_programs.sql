-- dim_deel_engage_learning_programs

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
        p.unique_key,
        p.learning_program_id,
        p.organization_id,
        p.title,
        p.journey_id,
        p.journey_title,
        p.position,
        p.is_completion_required,
        p.created_by_hris_organization_user_id,
        p.draft_for_id,
        p.marked_as_deleted_by_hris_organization_user_id,
        p.updated_by_hris_organization_user_id,
        p.is_time_based,
        p.is_self_enrollment_allowed,
        p.created_at,
        p.published_at,
        p.recently_edited_at,
        p.archived_at,
        p.marked_as_deleted_at,
        p.updated_at
    from {{ ref('int_deel_engage_learning_programs') }} as p
)

select * from final
