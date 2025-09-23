-- stg_deel_public__hris_employments.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as hris_employment_id,
        hris_profile_id,
        contract_oid,
        team_id,
        client_legal_entity_id,

        -- Strings
        job_title,
        seniority_level,
        hiring_status,
        amendment_status,
        contract_coverage,
        name,
        state,
        country,
        invitation_status,

        -- Numerics

        -- Booleans
        is_primary,

        -- Dates
        start_date,
        to_timestamp_ntz(completion_date)::date as completion_date,

        -- Timestamps
        invitation_send_at::timestamp_tz as invitation_send_at,
        to_timestamp_ntz(created_at) as created_at,
        to_timestamp_ntz(updated_at) as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'hris_employments') }}
    where "_meta/op" != 'd'
)

select *
from final
