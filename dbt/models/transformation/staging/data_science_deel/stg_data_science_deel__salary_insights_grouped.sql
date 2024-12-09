-- stg_data_science_deel__salary_insights_grouped.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['country', 'currency', 'job_title', 'seniority_level']) }} as unique_key,

        -- Strings
        country,
        currency,
        job_title,
        seniority_level,
        confidence,
        inference,

        -- Numbers
        original_salary_count,
        combined_salary_count,
        median,
        d1,
        d9,

        -- Booleans

        -- Timestamps
        calculated_at,
        saved_at,

        -- Semi-structured
        histogram,
        deciles
    from {{ source('data_science', 'salary_insights_grouped') }}
)

select *
from final
