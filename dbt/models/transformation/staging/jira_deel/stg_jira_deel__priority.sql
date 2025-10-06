-- stg_jira_deel__priority

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        id,

        -- Strings
        name,
        description,
        case
            when name = 'Urgent' then '1) Urgent'
            when name = 'High' then '2) High'
            when name = 'Medium' then '3) Medium'
            when name = 'Low' then '4) Low'
            when name = 'No priority' then '5) No priority'
            else '5) No priority'
        end as priority_order,
        coalesce(name, 'No priority') as priority,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at

        -- Semi-structured data


    from
        {{ source('jira_stream', 'issue_priorities') }}
)

select *
from final
