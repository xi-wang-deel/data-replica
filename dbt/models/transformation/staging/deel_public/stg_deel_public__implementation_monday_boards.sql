-- stg_deel_public__implementation_monday_boards.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as monday_board_id,
        board_id,
        synced_by,

        -- Strings
        name as board_name,
        board_status,
        data:permissions::string as board_permissions,

        -- Numerics
        data:items_count::float as items_count,

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        last_sync_at::timestamp_tz as last_sync_at

    from {{ source('deel_public_stream', 'implementation_monday_boards') }}
    where "_meta/op" != 'd'
)

select *
from final
