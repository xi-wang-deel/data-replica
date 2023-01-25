{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    board_id,
    issue_id,
    _fivetran_synced,
    _fivetran_deleted
from {{ source('jira', 'issue_board') }}
