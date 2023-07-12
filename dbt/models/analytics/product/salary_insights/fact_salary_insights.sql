-- fact_salary_insights.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
) }}

with final as (
    select
        salary_insight_id,
        job_title,
        job_title_fuzzy,
        seniority_id,
        seniority_level,
        country,
        currency,
        confidence,
        d1,
        median,
        d9,
        histogram,

        created_at,
        updated_at

    from {{ ref('stg_deel_public__salary_insights') }}
)

select *
from final
