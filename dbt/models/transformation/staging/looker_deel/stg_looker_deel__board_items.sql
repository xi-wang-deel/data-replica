--- stg_looker_deel__board_items.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        id as board_item_id,

        -- IDs
        board_section_id,
        dashboard_id,
        look_id,
        lookml_dashboard_id,
        content_favorite_id,
        content_metadata_id,


        -- strings
        title as board_item_title,
        custom_title,
        content_created_by,
        description,
        custom_description,
        url as item_url,
        custom_url,
        image_url,
        custom_image_url,
        location as item_folder_location,


        -- Numerics
        view_count as item_view_count,
        favorite_count as item_favorite_count,
        "ORDER" as item_order,

        -- Booleans
        use_custom_description as is_item_using_custom_description,
        use_custom_image as is_item_using_custom_image,
        use_custom_title as is_item_using_custom_title,
        use_custom_url as is_item_using_custom_url,

        -- timestamps
        inserted_at,
        nullif(content_updated_at, '')::timestamp as content_updated_at,

        -- Semi-structured Data
        can as user_board_permissions


    from {{ source('api', 'looker_board_items') }}
)

select *
from final
