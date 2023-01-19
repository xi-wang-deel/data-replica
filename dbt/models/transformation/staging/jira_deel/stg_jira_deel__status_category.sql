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
    _fivetran_synced
from {{ source('jira', 'status_category') }}
