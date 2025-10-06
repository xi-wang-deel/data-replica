-- dim_jira_boards.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with boards as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['issue_b.issue_id', 'board.board_id',]) }} as unique_key,
        issue_b.issue_id as issue_id,
        board.board_id,

        -- Strings
        board.board_name,
        board.board_type

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from
        {{ ref('stg_jira_deel__issue_board') }} as issue_b
        left join {{ ref('stg_jira_deel__board') }} as board
            on issue_b.board_id = board.board_id
    where
        issue_b.issue_id is not null
        and board.board_id is not null
)

select *
from boards
