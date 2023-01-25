{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id,
    name as field_name,
    is_custom,
    is_array,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('jira', 'field') }}
