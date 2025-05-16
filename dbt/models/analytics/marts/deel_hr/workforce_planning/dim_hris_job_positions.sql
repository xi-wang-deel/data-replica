-- dim_hris_job_positions.sql

{{ config(
    materialized = 'view',
    unique_key = 'job_position_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
) }}

with final as (
    select

        -- Primary Key
        job_position_id,

        -- IDs
        hris_job_request_id,
        hris_job_profile_id,
        organization_id,
        seniority_id,
        job_title_id,
        approval_request_id,

        -- Strings
        cost_range_upper_bound,
        cost_range_currency,
        status,
        cost_range_lower_bound,
        priority,
        reason,
        role_code,

        -- Numerics

        -- Booleans
        is_sensitive,
        is_first_organization_job_position,
        has_active_ats_integration,
        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        start_date,

        -- Semi-structured data
        employment_type

        -- Other

    from {{ ref('int_deel_hr__hris_job_positions') }}
)

select *
from final
