{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    issue_id,
    request_type_id,
    service_desk_id,
    link,
    _fivetran_synced
from {{ source('jira', 'request') }}
