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
        -- IDs
        id as sprint_id,
        originboardid as board_id,

        -- Strings
        name,
        goal,
        state,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        startdate as start_date,
        enddate as end_date,
        completedate as complete_date,
        date_trunc('second', flow_published_at) as _fivetran_synced,
        date_trunc('second', flow_published_at) as _record_synced_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        "_meta/op" = 'd' as _record_deleted

        -- Semi-structured data


    from
        {{ source('jira_stream', 'sprints') }}
    where "_meta/op" != 'd'
)

select *
from final
