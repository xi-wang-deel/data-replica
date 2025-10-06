-- stg_deel_public__contract_action_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_action_event_id,
        initiated_by_profile_id,
        contract_id,
        team_id,
        data['contract']['teamId']::text as team_id_new,

        -- Strings
        type as event_type,
        reason as event_action,
        ip,
        profile_name,
        data['contract']['invitedContractorEmail']::text as invited_contractor_email,
        data['contract']['invitedClientEmail']::text as invited_client_email,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,

        -- Semi-structured data

    from {{ source('deel_public_stream', 'contract_action_events') }}
)

select *
from final
