-- stg_deel_public__contract_hourly_report_preset_events.sql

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
        id as contract_hourly_report_preset_events_id,
        contract_id,
        profile_id,

        -- Strings
        event_name,

        -- Timestamps
        created_at::timestamp_tz as event_created_at


    from {{ source('deel_public_stream', 'contract_hourly_report_preset_events') }}
    where
        "_meta/op" != 'd'
        and contract_hourly_report_preset_events_id not in ('6787', '14733') --product bugs causing duplicates
)

select *
from final
