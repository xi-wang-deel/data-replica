-- stg_deel_it_public__notes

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
        source as source_table,
        text as note,
        shipment_id,
        inspection_id,
        item_id,
        repair_id

    from {{ source('deelit_public_stream', 'notes') }}
    where deleted_at is null

)

select *
from final
