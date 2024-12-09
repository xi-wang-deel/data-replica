-- stg_data_science_deel__salary_insights_state.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['country', 'state', 'currency', 'job_title', 'seniority_level']) }} as unique_key,

        -- Strings
        country,
        state,
        currency,
        job_title,
        seniority_level,

        -- Numbers
        combined_salary_count,
        median,
        d1,
        d9,

        -- Booleans

        -- Timestamps
        saved_at,

        -- Semi-structured
        histogram,
        deciles
    from {{ source('data_science', 'salary_insights_state') }}
)

select *
from final
