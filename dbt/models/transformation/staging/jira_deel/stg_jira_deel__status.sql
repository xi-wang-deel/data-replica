{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id,
    description,
    name,
    status_category_id,
    _fivetran_synced
from {{ source('jira', 'status') }}
