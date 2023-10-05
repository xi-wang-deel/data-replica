-- stg_jira_deel__status.sql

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
        status_category_id,
        _fivetran_synced
    from
        {{ source('jira', 'status') }}
)

select *
from final
