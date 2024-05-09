-- stg_deel_oauth2__events.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_oauth2',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as event_id,
        event_type_id::varchar as event_type_id,
        organization_id::varchar as organization_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp as event_created_at,
        updated_at::timestamp as event_updated_at,
        _fivetran_synced::timestamp as fivetran_synced_at,

        -- Semi-structured data
        data as data_json,
        payload as payload_json

    from {{ source('oauth2_webhooks', 'raw_events') }}
    where _fivetran_deleted = false

)

select * from final
