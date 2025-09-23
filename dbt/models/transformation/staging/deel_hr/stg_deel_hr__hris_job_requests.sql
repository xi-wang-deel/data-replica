-- stg_deel_hr__hris_job_requests

{{
  config(
    materialized = 'view',
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as job_request_id,

        -- IDs
        requester_hris_profile_id,
        organization_id,

        -- Strings
        status,
        name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        submission_date::timestamp_tz as submission_date,
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hris_job_requests') }}
    where "_meta/op" != 'd'
)

select *
from final
