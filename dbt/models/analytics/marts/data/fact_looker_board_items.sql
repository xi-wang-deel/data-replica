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

board_sections as (
    select *
    from {{ ref('stg_looker_deel__board_sections') }}
),

boards as (
    select *
    from {{ ref('stg_looker_deel__boards') }}
),

final as (

    select

        -- Primary Key
        b.board_id,
        bs.board_section_id,
        bi.board_item_id,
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
        board_sections as bs
        left join board_items as bi
            on bs.board_section_id = bi.board_section_id
        left join boards as b
            on bs.board_id = b.board_id
        left join looker_users as u
            on b.board_creator_id = u.user_id
    where bi.board_item_id is not null
)

select *
from final
