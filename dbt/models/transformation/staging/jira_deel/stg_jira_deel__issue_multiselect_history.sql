{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    lower(field_id) as field_id, -- using lower alters value 'fixVersions'
    issue_id,
    time,
    _fivetran_id,
    value,
    is_active,
    author_id,
    _fivetran_synced
from {{ source('jira', 'issue_multiselect_history') }}
