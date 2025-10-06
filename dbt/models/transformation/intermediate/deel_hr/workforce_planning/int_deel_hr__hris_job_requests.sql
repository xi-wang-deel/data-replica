-- int_deel_hr__hris_job_requests.sql

{{ config(
    materialized = 'table',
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
        coalesce(
            row_number() over (partition by organization_id order by created_at, job_request_id) = 1,
            false
        ) as is_first_organization_job_request,
        -- Dates

        -- Timestamps
        submission_date,
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_deel_hr__hris_job_requests') }}
)

select *
from final
