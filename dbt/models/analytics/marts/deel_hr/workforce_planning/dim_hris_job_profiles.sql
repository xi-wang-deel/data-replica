-- dim_hris_job_profiles.sql

{{ config(
    materialized = 'view',
    unique_key = 'job_profile_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key
        job_profile_id,

        -- IDs
        organization_id,
        hris_job_family_id,

        -- Strings
        role_code,
        job_title,
        job_description,
        cost_range_currency,
        cost_range_upper_bound,
        cost_range_lower_bound,

        -- Numerics
        seniority,

        -- Booleans
        is_first_organization_job_profile,
        -- Dates

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ ref('int_deel_hr__hris_job_profiles') }}
)

select * from final
