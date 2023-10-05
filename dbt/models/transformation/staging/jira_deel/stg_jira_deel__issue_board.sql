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
        board_id,
        issue_id,
        _fivetran_synced,
        _fivetran_deleted
    from
        {{ source('jira', 'issue_board') }}
)

select *
from final
