-- stg_deel_it_public__collection_request_items

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- ids
        id,
        collection_request_id,
        assignment_id,

        -- strings
        manufacturer_packaging_status,
        cardboard_box_packaging_status,
        missing_item_note,

        -- booleans
        has_charging_block,
        missing_item,
        disabled,
        has_charging_cable

    from {{ source('deelit_public_stream', 'collection_request_items') }}

    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select * from final
