{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

select
    id,
    key,
    name,
    project_type_key,
    description,
    project_category_id,
    lead_id,
    permission_scheme_id,
    _fivetran_deleted,
    _fivetran_synced
from {{ source('jira', 'project') }}
