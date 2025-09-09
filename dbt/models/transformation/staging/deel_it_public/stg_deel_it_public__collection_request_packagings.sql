-- stg_deel_it_public__collection_request_packagings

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

        -- strings
        status,
        tracking_link,
        tracking_reference

    from {{ source('deelit_public_stream', 'collection_request_packagings') }}

    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select * from final
