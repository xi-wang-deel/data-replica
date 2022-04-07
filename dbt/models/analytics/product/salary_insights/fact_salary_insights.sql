{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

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

from {{ active_snapshot('salary_insights_snapshot') }}
