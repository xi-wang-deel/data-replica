-- stg_deel_it_public__item_codes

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
        item_id,

        -- Strings
        code as barcode,
        created_by,
        updated_by,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deelit_public_stream', 'item_codes') }}
    where "_meta/op" != 'd'

)

select *
from final
