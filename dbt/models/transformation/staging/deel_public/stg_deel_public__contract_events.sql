-- stg_deel_public__contract_events.sql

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
        id as contract_event_id,
        contractid as contract_id,
        adminuserid as admin_user_id,
        profileid as profile_id,
        public_id,

        -- Strings
        type,
        payload['type'] as payload_type,
        payload['to'] as email_address,

        -- Timestamps
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(payload) as payload,

    from {{ source('deel_public_stream', 'contractevents') }}
    where "_meta/op" != 'd'
)

select *
from final
