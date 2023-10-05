-- stg_jira_deel__issue_type.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id,
        name,
        case
            when lower(name) in ('sub-task', 'subtask') then 'Subtask'
            else name
        end as issue_type,
        description,
        subtask,
        _fivetran_synced
    from
        {{ source('jira', 'issue_type') }}
)

select *
from final
