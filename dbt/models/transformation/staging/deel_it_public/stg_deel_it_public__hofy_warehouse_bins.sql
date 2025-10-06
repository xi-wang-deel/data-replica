-- stg_deel_it_public__hofy_warehouse_bins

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
        id,
        hofy_warehouse_id,

        -- Strings
        identifier

    from {{ source('deelit_public_stream', 'hofy_warehouse_bins') }}
    where "_meta/op" != 'd'

)

select *
from final
