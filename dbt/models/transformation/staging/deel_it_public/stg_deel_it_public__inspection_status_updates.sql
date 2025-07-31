-- stg_deel_it_public__inspection_status_updates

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
        status,
        updated_at,
        inspection_id,
        updated_by_user_id
    from {{ source('deelit_public_stream', 'inspection_status_updates') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
