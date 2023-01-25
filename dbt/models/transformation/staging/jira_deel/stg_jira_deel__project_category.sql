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
    _fivetran_synced
from {{ source('jira', 'project_category') }}
