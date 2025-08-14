-- stg_deel_it_public__hris_configs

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
        organization_id,
        platform,
        status,
        cast(first_sync_at as timestamp) as first_sync_at,
        row_number() over (
            partition by organization_id, status
            order by cast(first_sync_at as timestamp) desc
        ) as idx_latest_sync

    from {{ source('deelit_public_stream', 'hris_configs') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
