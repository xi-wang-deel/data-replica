-- fact_ds_salary_insights.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['ds_monthly', 'product']
) }}

with final as (
    select
        country,
        currency,
        job_title,
        job_cluster,
        seniority_level,

        confidence,
        confidence_value,
        inference,
        original_salary_count,
        combined_salary_count,
        median,
        d1,
        d9,

         -- Timestamps
        calculated_at::date as calculated_date,
        saved_at::date as saved_date,

        -- Semi-structured
        histogram,
        deciles,

        {{ dbt_utils.generate_surrogate_key(['country', 'job_title', 'seniority_level', 'calculated_date']) }} as salary_insight_key,

    from {{ ref('stg_data_science_deel__salary_insights') }}
)

select *
from final
