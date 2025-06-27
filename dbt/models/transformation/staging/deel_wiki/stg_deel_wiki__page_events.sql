-- stg_deel_wiki__page_events

{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'deel_wiki',
    unique_key=['page_event_id'],
    tags = ['daily']
  )
}}

with final as (

    select
        -- IDs
        id as page_event_id,
        page_id,
        user_id,

        -- Strings
        source as event_source,
        event_type,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        timestamp as event_created_at,
        flow_published_at as _record_synced_at

    from {{ source('wikijs_deel_stream', 'page_events') }}
    where
        "_meta/op" != 'd'
    {% if is_incremental() %}
        and _record_synced_at > (select max(_record_synced_at) from {{ this }}) -- noqa
    {% endif %}

)

select *
from final
