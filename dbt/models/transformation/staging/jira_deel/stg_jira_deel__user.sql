{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id,
    locale,
    time_zone,
    email,
    name as user_name,
    username,
    _fivetran_synced
from {{ source('jira', 'user') }}
