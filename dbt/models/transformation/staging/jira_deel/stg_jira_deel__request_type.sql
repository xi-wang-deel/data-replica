{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id as request_id,
    service_desk_id,
    name,
    description,
    issue_type_id,
    project_id,
    _fivetran_synced
from {{ source('jira', 'request_type') }}
