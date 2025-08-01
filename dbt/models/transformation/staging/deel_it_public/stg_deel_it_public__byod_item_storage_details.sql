-- stg_deel_it_public__byod_item_storage_details

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- IDs
        id as byod_item_storage_details_id,
        byod_order_item_id,
        store_and_reuse_contract_detail_id

    from {{ source('deelit_public_stream', 'byod_item_storage_details') }}
    where "_meta/op" != 'd'

)

select *
from final
