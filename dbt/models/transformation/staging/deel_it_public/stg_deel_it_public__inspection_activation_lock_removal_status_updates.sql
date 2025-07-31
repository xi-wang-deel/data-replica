-- stg_deel_it_public__inspection_activation_lock_removal_status_updates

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
        inspection_id,
        status,
        updated_by_user_id,
        updated_at,
        row_number() over (
            partition by inspection_id
            order by updated_at desc
        ) as idx_inspection_update_desc
    from {{ source('deelit_public_stream', 'inspection_activation_lock_removal_status_updates') }}
    --Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
