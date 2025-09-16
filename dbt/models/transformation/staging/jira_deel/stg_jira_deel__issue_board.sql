-- stg_jira_deel__issue_board.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['board_id', 'issue_id']) }} as unique_key,
        board_id,
        issue_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        _fivetran_synced,
        _fivetran_deleted

        -- Semi-structured data


    from
        {{ source('jira', 'issue_board') }}
)

select *
from final
