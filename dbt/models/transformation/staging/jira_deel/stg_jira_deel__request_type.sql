-- stg_jira_deel__request_type.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id as request_id,
        service_desk_id,
        name,
        description,
        issue_type_id,
        project_id,
        _fivetran_synced
    from
        {{ source('jira', 'request_type') }}
)

select *
from final
