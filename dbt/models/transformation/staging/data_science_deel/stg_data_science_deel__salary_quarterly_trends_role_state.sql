-- stg_data_science_deel__salary_quarterly_trends_role_state.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['country', 'state', 'job_title', 'seniority_level',
            'employee_or_contractor', 'year', 'quarter']) }} as unique_key,

        -- Strings
        country,
        state,
        job_title,
        seniority_level,
        employee_or_contractor,

        -- Numbers
        year,
        quarter,
        median_salary,
        data_points,

        -- Booleans

        -- Timestamps
        saved_at

        -- Semi-structured
    from {{ source('data_science', 'salary_quarterly_trends_role_state') }}
)

select *
from final
