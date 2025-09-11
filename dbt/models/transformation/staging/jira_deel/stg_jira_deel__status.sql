-- stg_jira_deel__status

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
        description,
        name,
        case
            when lower(name) in ('to do') then 'To Do'
            when lower(name) in ('work in progress') then 'In Progress'
            else name
        end as status_name,
        "statusCategory/id" as status_category_id,
        flow_published_at::timestamp_tz as _fivetran_synced,
        flow_published_at::timestamp_tz as _record_synced_at
    from
        {{ source('jira_stream', 'workflow_statuses') }}
    where
        id is not null
)

select *
from final
