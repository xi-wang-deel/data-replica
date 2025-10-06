-- dim_deel_engage_health_and_safety_completions.sql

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
        hris_organization_user_id,
        organization_id,
        text,
        label,
        assignable_type,
        assignable_id,
        journey_title,
        journey_description,
        created_at,
        updated_at
    from {{ ref('int_deel_engage_health_and_safety_completions') }}
)

select * from final
