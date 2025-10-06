-- stg_netsuite_deel__invoice_events.sql

{{
  config(
    materialized = 'view',
    schema = 'netsuite',
    unique_key = 'invoice_event_id',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as invoice_event_id,
        event_id,
        invoice_id,
        event,

        -- Strings
        invoice_status,
        invoice_domain,
        status,
        error,
        reason,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('netsuite_pg_public', 'invoice_events') }}
    where _fivetran_deleted = false
)

select *
from final
