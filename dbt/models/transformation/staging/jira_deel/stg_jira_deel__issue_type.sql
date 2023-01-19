{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id,
    name,
    description,
    subtask,
    _fivetran_synced
from {{ source('jira', 'issue_type') }}
