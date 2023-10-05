-- stg_jira_deel__epic.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id as epic_issue_id,
        key as epic_key,
        name,
        summary as epic_name,
        done,
        _fivetran_synced
    from
        {{ source('jira', 'epic') }}
)

select *
from final
