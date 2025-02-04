-- int_deel_hr__hris_job_positions.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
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
        sensitive as is_sensitive,
        coalesce(
            row_number() over (partition by organization_id order by created_at, job_position_id) = 1,
            false
        ) as is_first_organization_job_position,
        -- Dates

        -- Timestamps
        updated_at,
        created_at,
        start_date,

        -- Semi-structured data
        employment_type

        -- Other

    from {{ ref('stg_deel_hr__hris_job_positions') }}
)

select *
from final
