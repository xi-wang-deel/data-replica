-- stg_monday__item.sql

{{ config(
    materialized = 'view',
    schema = 'monday',
    tags = ['bi_daily']
  )
}}

with base_board_data as (
    select
        id as item_id,
        name as item_name,
        email,
        state,
        updated_at,
        created_at,
        creator_id,
        "group/id" as group_id,
        "board/id" as board_id,
        "parent_item/id" as parent_item_id,
        coalesce("_meta/op" = 'd', false) as _record_deleted,
        coalesce("_meta/op" = 'd', false) as _fivetran_deleted,
        flow_published_at as _record_synced_at,
        flow_published_at as _fivetran_synced_at
    from {{ source('monday_stream', 'items') }}
    where
        ("_meta/op" != 'd' or "_meta/op" is null)
        or ("_meta/op" = 'd' and "board/id" = 1726473154)
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['board_id', 'item_id']) }} as unique_key,
        board_id,
        item_id,
        parent_item_id,
        group_id,
        email,
        item_name,
        updated_at,
        state,
        created_at,
        creator_id,
        _fivetran_deleted
    from base_board_data
)

select *
from final
