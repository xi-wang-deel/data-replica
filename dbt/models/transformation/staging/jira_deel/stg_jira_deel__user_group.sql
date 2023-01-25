{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    user_id,
    group_name,
    _fivetran_synced
from {{ source('jira', 'user_group') }}
