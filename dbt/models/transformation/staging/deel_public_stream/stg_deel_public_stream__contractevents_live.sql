-- stg_deel_public_stream__contractevents_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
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
        createdat as created_at,
        updatedat as updated_at,

        -- Semi-structured data
        payload

    from {{ source('deel_public_stream', 'contractevents_live') }}
    where "_meta/op" != 'd'
)

select *
from final
