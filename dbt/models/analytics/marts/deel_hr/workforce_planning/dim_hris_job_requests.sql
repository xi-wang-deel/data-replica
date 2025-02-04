-- dim_hris_job_requests.sql

{{ config(
    materialized = 'view',
    unique_key = 'job_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (
    select
        -- Primary Key
        job_request_id,

        -- IDs
        requester_hris_profile_id,
        organization_id,

        -- Strings
        status,
        name,

        -- Numerics

        -- Booleans
        is_first_organization_job_request,
        -- Dates

        -- Timestamps
        submission_date,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other
    from {{ ref('int_deel_hr__hris_job_requests') }}
)

select *
from final
