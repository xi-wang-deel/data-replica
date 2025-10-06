-- stg_deel_public__legal_entity_key_events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (

    select
        -- IDs
        id as legal_entity_event_id,
        legal_entity_id,

        -- Strings
        lower(type) as event_type,
        lower(status) as event_status,
        lower(icon) as event_icon,
        title as event_title,
        description as event_description,
        lower(responsibility) as responsibility,

        -- Numerics
        -- Booleans

        -- Dates
        start_date::date as event_start_date,
        end_date::date as event_end_date,

        -- Timestamps
        created_at::timestamp_tz as event_created_at,
        updated_at::timestamp_tz as event_updated_at,
        _record_merged_at::timestamp_tz as fivetran_synced_at

        -- Semi-structured data
    from {{ source('deel_public_stream', 'legal_entity_key_events') }}
    where
        "_meta/op" != 'd'
        and {{ filter_out_test_entity_id('legal_entity_id') }}

)

select *
from final
