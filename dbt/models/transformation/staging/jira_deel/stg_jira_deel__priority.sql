-- stg_jira_deel__priority.sql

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
        _fivetran_synced
    from
        {{ source('jira', 'priority') }}
)

select *
from final
