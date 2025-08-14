-- stg_deel_it_public__shipment_tracking_updates

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        created_at,
        updated_at,
        shipment_tracking_id,
        estimated_date_of_arrival,
        status,
        message,
        location,
        is_late
    from {{ source('deelit_public_stream', 'shipment_tracking_updates') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
