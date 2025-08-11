-- stg_deel_it_public__addons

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
        name,
        addon_type,
        target,
        is_premium,
        is_public

    from {{ source('deelit_public_stream', 'addons') }}
    
    where "_meta/op" != 'd'

)

select *
from final
