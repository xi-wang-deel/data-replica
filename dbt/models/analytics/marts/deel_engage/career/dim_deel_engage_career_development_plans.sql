-- dim_deel_engage_career_development_plans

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
        development_plan_id,
        organization_id,
        title,
        is_created_from_template,
        development_plan_template_id,
        template_created_by_hris_organization_user_id,
        start_date,
        end_date
    from {{ ref('int_deel_engage_career_development_plans') }}
)

select * from final
