-- stg_deel_it_public__hofy_subsidiaries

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
        cast(name as string) as hofy_subsidiary_name,
        located_in,
        alias
    from {{ source('deelit_public_stream', 'hofy_subsidiaries') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
