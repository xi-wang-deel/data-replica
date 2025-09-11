-- stg_deel_it_public__repair_status_updates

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
        id as repair_status_update_id,
        repair_id,
        created_by,
        updated_by,

        -- Timestamps
        created_at,
        updated_at


    from {{ source('deelit_public_stream', 'repair_status_updates') }}
    -- Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
