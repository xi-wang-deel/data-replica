-- stg_deel_it_public__product_hardware_policies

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
        product_id,
        hardware_policy_id
    from {{ source('deelit_public_stream', 'product_hardware_policies') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
