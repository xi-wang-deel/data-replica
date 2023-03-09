{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id as service_desk_id,
    name,
    _fivetran_synced
from {{ source('jira', 'service') }}
