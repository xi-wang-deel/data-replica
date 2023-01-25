{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    field_id,
    issue_id,
    time,
    _fivetran_id,
    value,
    is_active,
    author_id,
    _fivetran_synced
from {{ source('jira', 'issue_multiselect_history') }}
