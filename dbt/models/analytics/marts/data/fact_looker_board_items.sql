-- fact_looker_board_items.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with looker_users as (
    select *
    from {{ ref('stg_looker_deel__users') }}
),

board_items as (
    select *
    from {{ ref('stg_looker_deel__board_items') }}
),

boards as (
    select *
    from {{ ref('stg_looker_deel__boards') }}
),

unnest_board_items as ( --unnest array key-values to get section_id and board_item_id
    select
        b.board_id,
        b.board_content_metadata_id,
        b.board_creator_id,
        b.created_at,
        b.board_title,
        b.board_description,
        item.value:board_section_id::string as board_section_id,
        item.value:id::string as board_item_id
    from
        boards as b,
        lateral flatten(input => board_sections) as section, --noqa
        lateral flatten(input => section.value:board_items) as item
),


final as (

    select

        -- Primary Key
        b.board_id,
        b.board_section_id,
        b.board_item_id,
        bi.dashboard_id,
        bi.look_id,

        -- IDs


        -- Strings
        b.board_title,
        b.board_description,
        u.user_email as board_creator_email,


        --numerics


        --booleans


        -- Dates

        -- Timestamps
        b.created_at as board_created_at,
        bi.content_updated_at

        -- Semi-structured Data

    from
        unnest_board_items as b
        left join looker_users as u
            on b.board_creator_id = u.user_id
        left join board_items as bi
            on b.board_item_id = bi.board_item_id
)

select *
from final
