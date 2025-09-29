-- dim_deel_engage_goal_reports

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'engage',
    tags = ['daily', 'engage'],
    enabled = false
  )
}}

with final as (
    select
        goal_report_id,
        company_id,
        report_requested_at,
        report_generation_started_at,
        report_generated_at,
        report_created_at,
        report_updated_at
    from {{ ref('stg_deel_engage__goal_reports') }}
)

select * from final
