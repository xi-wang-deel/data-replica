-- fact_deel_engage_tags.sql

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
        tagging_id,
        taggable_id,
        competency_category_id,
        created_by_hris_organization_user_id,
        organization_id,
        tag_title,
        taggable_type,
        tag_created_at,
        tag_assigned_at
    from {{ ref('int_deel_engage_tags') }}
)

select * from final
