-- stg_looker_deel__board_sections.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        id as board_section_id,

        -- IDs
        board_id,

        -- strings
        title as board_section_title,
        description as board__section_description,


        -- Numerics

        -- Booleans

        -- timestamps
        created_at,
        inserted_at,
        deleted_at,

        -- Semi-structured Data
        item_order as board_item_order,
        visible_item_order as board_visible_item_order,
        can as user_board_sections_permissions


    from {{ source('api', 'looker_board_sections') }}
    where deleted_at is null
)

select *
from final
