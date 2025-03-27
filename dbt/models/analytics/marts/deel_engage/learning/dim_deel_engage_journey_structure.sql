-- dim_deel_engage_journey_structure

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
        journey_id,
        organization_id,
        visibility_type,
        journey_title,
        journey_type,
        journey_created_at,
        journey_published_at,
        created_by_hris_organization_user_id,
        description,
        step_id,
        step_title,
        step_created_at
            as task_id,
        task_type,
        task_created_at
    from {{ ref('int_deel_engage_journey_structure') }}
)

select * from final
