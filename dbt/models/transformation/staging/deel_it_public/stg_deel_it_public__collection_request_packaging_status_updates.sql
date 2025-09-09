-- stg_deel_it_public__collection_request_packaging_status_updates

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
        collection_request_packaging_id,
        updated_by_user_id,

        -- strings
        status,

        -- timestamps
        updated_at

    from {{ source('deelit_public_stream', 'collection_request_packaging_status_updates') }}

    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select * from final
