-- stg_deel_it_public__warehouses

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
        address_id,
        hofy_warehouse_id,
        name
    from {{ source('deelit_public_stream', 'warehouses') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select *
from final
