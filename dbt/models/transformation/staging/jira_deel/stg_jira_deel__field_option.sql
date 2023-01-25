{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id,
    parent_id,
    name as field_option_name,
    _fivetran_synced
from {{ source('jira', 'field_option') }}
