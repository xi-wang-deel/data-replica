-- stg_deel_it_public__hosts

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
        item_id,
        serial_number,
        agent_installed

    from {{ source('deelit_public_stream', 'hosts') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select *
from final
