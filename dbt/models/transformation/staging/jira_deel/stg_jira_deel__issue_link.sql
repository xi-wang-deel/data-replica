{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    issue_id,
    related_issue_id,
    relationship,
    _fivetran_synced
from {{ source('jira', 'issue_link') }}
