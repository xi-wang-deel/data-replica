-- fact_hiring_salary_insight_reports.sql
{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

with stg_hiring_salary_insight_reports as (
    select *
    from {{ ref('stg_deel_public__hiring_salary_insight_reports') }}
),

final as (
    select
        -- Primary Key

        -- IDs
        h.hiring_salary_insight_report_id,
        h.profile_id,
        h.organization_id,

        -- Strings
        h.upload_type,
        h.url,
        h.report_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        h.created_at,
        h.updated_at,
        h.sent_at

        -- Semi-structured data

        -- Other

    from
        stg_hiring_salary_insight_reports as h
)

select *
from final
