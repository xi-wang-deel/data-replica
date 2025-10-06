-- stg_deel_public__contract_premium_event.sql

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
        id as contract_premium_event_id,
        contract_id,
        profile_id,
        policy_id,

        -- Strings
        event_type,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        effective_at::timestamp_tz as effective_at

    from {{ source('deel_public_stream', 'contract_premium_event') }}
    where
        "_meta/op" != 'd'
)

select *
from final
