-- stg_deel_public__hris_job_position_integrations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as hris_job_position_integration_id,

        -- IDs
        hris_job_position_id,
        organization_id,
        integration_id as ats_integration_id,

        -- Strings
        integration_type as ats_integration_type,
        status as hris_job_position_integration_status,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public_stream', 'hris_job_position_integrations') }}
    where "_meta/op" != 'd'
)

select *
from final
