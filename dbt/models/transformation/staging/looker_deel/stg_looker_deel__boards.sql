-- stg_looker_deel__boards.sql

{{ config(
    materialized = 'view',
    schema = 'looker_deel',
    tags = ['hourly']
) }}

with final as (
    select

        -- Primary Key
        id as board_id,

        -- IDs
        user_id as board_creator_id,
        content_metadata_id as board_content_metadata_id,


        -- strings
        title as board_title,
        description as board_description,


        -- Numerics

        -- Booleans
        primary_homepage as is_board_primary_homepage,

        -- timestamps
        created_at,
        inserted_at,
        deleted_at,

        -- Semi-structured Data
        section_order as board_section_order,
        board_sections,
        can as user_board_permissions


    from {{ source('api', 'looker_boards') }}
    where deleted_at is null
)

select *
from final
