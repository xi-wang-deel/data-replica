-- stg_jira_deel__epic

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select distinct -- Remove the duplicated records caused by milisecond on flow_published_at 
        id as epic_issue_id,
        key as epic_key,
        name,
        summary as epic_name,
        done,
        "_meta/op" = 'd' as _record_deleted,
        date_trunc('second', flow_published_at) as _fivetran_synced
    from
        {{ source('jira_stream', 'epics') }}
    where
        id is not null
)

select *
from final
