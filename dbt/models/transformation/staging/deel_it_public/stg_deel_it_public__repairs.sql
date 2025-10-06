-- stg_deel_it_public__repairs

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
        id as repair_id,
        'RPR-' || upper(left(id, 8)) as public_id,
        user_id,
        warehouse_id,
        item_id,
        replacement_item_id,
        contract_id,
        assigned_user_id,
        created_by,
        updated_by,

        -- Strings
        status as repair_status,

        -- Dates
        status_updated_on as status_updated_date,

        -- Timestamps
        cancelled_at,
        created_at,
        updated_at

    from {{ source('deelit_public_stream', 'repairs') }}
    -- Remove deleted rows
    where "_meta/op" != 'd'

)

select *
from final
