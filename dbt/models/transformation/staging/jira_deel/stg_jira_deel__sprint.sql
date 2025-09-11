-- stg_jira_deel__sprint

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select distinct -- Remove the duplicated records caused by milisecond on flow_published_at 
        id as sprint_id,
        name,
        startdate as start_date,
        enddate as end_date,
        completedate as complete_date,
        originboardid as board_id,
        goal,
        state,
        date_trunc('second', flow_published_at) as _fivetran_synced,
        date_trunc('second', flow_published_at) as _record_synced_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        "_meta/op" = 'd' as _record_deleted
    from
        {{ source('jira_stream', 'sprints') }}
    where "_meta/op" != 'd'
)

select *
from final
