-- stg_deel_it_public__addresses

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
        state,
        country,
        post_code,
        line_1 || ' ' || line_2 as address
    from {{ source('deelit_public_stream', 'addresses') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
