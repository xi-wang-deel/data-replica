-- stg_deel_it_public__collection_request_status_updates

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
        created_by,
        updated_by,

        -- strings
        status,

        -- timestamps
        created_at,
        updated_at,
        status_updated_at

    from {{ source('deelit_public_stream', 'collection_request_status_updates') }}

    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select * from final
