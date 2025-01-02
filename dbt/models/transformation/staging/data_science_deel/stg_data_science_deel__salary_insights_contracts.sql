-- stg_data_science_deel__salary_insights_contracts.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_monthly']
) }}

with final as (
    select
        -- IDs
        contract_id,
        profile_id,
        organization_id,
        employee_or_contractor_id,

        -- Strings
        contract_type,
        job_title,
        job_title_clean,
        seniority_level,
        country,
        state,
        source,

        -- Numbers
        annual_salary,
        annual_salary_usd,
        annual_salary_usd_adjusted,

        -- Booleans
        is_active_now,
        is_seniority_level_extracted,
        is_seniority_level_reliable,

        -- Timestamps
        start_date,
        end_date,
        saved_at::date as saved_at
        -- Semi-structured
    from {{ source('data_science', 'salary_insights_contracts') }}
)

select *
from final
