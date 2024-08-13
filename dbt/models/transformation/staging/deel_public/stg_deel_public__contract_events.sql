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
        createdat as created_at,
        updatedat as updated_at

        -- Semi-structured data
        -- payload

    from {{ source('deel_public', 'contractevents') }}
    where _fivetran_deleted = false
)

select *
from final
