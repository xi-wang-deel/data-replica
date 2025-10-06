-- stg_deel_it_public__shipment_trackings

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
        shipment_id,
        external_id,
        provider,
        last_shipment_tracking_update_id
    from {{ source('deelit_public_stream', 'shipment_trackings') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
